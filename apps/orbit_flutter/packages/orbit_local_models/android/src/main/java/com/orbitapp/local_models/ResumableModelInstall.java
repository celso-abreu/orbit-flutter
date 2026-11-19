package com.orbitapp.local_models;

import java.io.DataInputStream;
import java.io.DataOutputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.RandomAccessFile;
import java.net.HttpURLConnection;
import java.net.URL;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/** Installs a pinned GGUF. Only bytes synced before an atomic checkpoint are resumable. */
final class ResumableModelInstall {
    private static final int STATE_VERSION = 1;
    private static final int TIMEOUT_MS = 30000;
    private static final int BUFFER_BYTES = 1024 * 1024;
    private static final long CHECKPOINT_BYTES = 16L * BUFFER_BYTES;
    private static final Pattern CONTENT_RANGE = Pattern.compile("bytes ([0-9]+)-([0-9]+)/([0-9]+)",
            Pattern.CASE_INSENSITIVE);

    interface Cancellation { void check() throws Failure; }
    interface Progress { void update(String stage, int percent); }
    interface DirectorySync { void sync(File directory) throws IOException; }
    interface FreeSpace { long available(File directory); }
    interface Convert { void run(File source, File prepared) throws Failure; }

    static final class Failure extends Exception {
        final String code;
        Failure(String code) { super(code); this.code = code; }
    }

    static final class Partial {
        final long bytes;
        final boolean incompatible;
        Partial(long bytes, boolean incompatible) {
            this.bytes = bytes;
            this.incompatible = incompatible;
        }
    }

    private final File directory;
    private final File ready;
    private final File source;
    private final File prepared;
    private final long size;
    private final URL url;
    private final String checksum;
    private final DirectorySync sync;

    ResumableModelInstall(File directory, String id, URL url, long size, String checksum, DirectorySync sync) {
        this.directory = directory;
        this.ready = readyFile(directory, id);
        this.source = sourceFile(directory, id);
        this.prepared = preparedFile(directory, id);
        this.url = url;
        this.size = size;
        this.checksum = checksum;
        this.sync = sync;
    }

    boolean installed() { return ready.isFile() && ready.length() > 0; }

    void cleanUpAfterInterruption() {
        // Only called on the serial file queue. A conversion is always restarted from its source.
        prepared.delete();
        if (installed() && stateFile(source).exists()) cleanUpAfterPublish();
    }

    void install(Cancellation cancellation, Progress progress, FreeSpace space, Convert convert)
            throws IOException, Failure {
        cancellation.check();
        if (installed()) return;
        if (!directory.isDirectory()) {
            if (!directory.mkdirs()) throw new Failure("storage");
            try { sync.sync(directory.getParentFile()); } catch (IOException failure) {
                throw new Failure("storage");
            }
        }
        delete(prepared);
        Partial partial = partial();
        if (partial != null && partial.incompatible) throw new Failure("resume_incompatible");
        long offset = partial == null ? 0 : partial.bytes;
        long required = (size - offset) + size + 64000000L;
        if (space.available(directory) < required) throw new Failure("no_space");
        if (offset < size) transfer(offset, cancellation, progress);
        cancellation.check();
        try {
            verify(cancellation, progress);
        } catch (Failure failure) {
            if (failure.code.equals("integrity")) discardSource(source);
            throw failure;
        }
        try {
            cancellation.check();
            progress.update("prepare", 0);
            convert.run(source, prepared);
            if (!prepared.isFile() || prepared.length() == 0) throw new Failure("prepare_failed");
            try (RandomAccessFile output = new RandomAccessFile(prepared, "rw")) {
                output.getFD().sync();
            } catch (IOException failure) {
                throw new Failure("storage");
            }
            cancellation.check();
            // Both paths are in the same private directory. The final file is never written in place.
            if (!prepared.renameTo(ready)) throw new Failure("storage");
            cleanUpAfterPublish();
        } finally {
            prepared.delete();
        }
    }

    private void cleanUpAfterPublish() {
        try {
            // Keep the source until the final directory entry has been synced. Retry on inventory.
            sync.sync(directory);
            discardSource(source);
        } catch (IOException | Failure ignored) { }
    }

    Partial partial() {
        if (!source.exists() || (source.isFile() && source.length() == 0)) return null;
        File state = stateFile(source);
        if (!source.isFile() || source.length() > size || !state.isFile() || state.length() > 4096) {
            return new Partial(0, true);
        }
        try (DataInputStream input = new DataInputStream(new FileInputStream(state))) {
            if (input.readInt() == STATE_VERSION && input.readUTF().equals(url.toExternalForm()) &&
                    input.readLong() == size && input.readUTF().equals(checksum)) {
                long saved = input.readLong();
                if (saved >= 0 && saved <= size && input.read() == -1) {
                    return new Partial(Math.min(saved, source.length()), false);
                }
            }
        } catch (IOException ignored) {
            // Do not append to an unrecognizable partial or discard it without consent.
        }
        return new Partial(0, true);
    }

    private void transfer(long offset, Cancellation cancellation, Progress progress) throws IOException, Failure {
        progress.update("download", percent(offset));
        HttpURLConnection connection = connect(offset, cancellation);
        try (InputStream input = connection.getInputStream(); RandomAccessFile output = openSource()) {
            cancellation.check();
            // Any tail beyond the last sync is not trusted after a crash.
            truncate(output, offset);
            if (offset == 0) checkpoint(output, 0);
            byte[] buffer = new byte[BUFFER_BYTES];
            long received = offset;
            long saved = offset;
            int last = percent(offset);
            try {
                while (received < size) {
                    cancellation.check();
                    int count = input.read(buffer, 0, (int) Math.min(buffer.length, size - received));
                    if (count == -1) throw new Failure("download_failed");
                    cancellation.check();
                    try {
                        output.write(buffer, 0, count);
                    } catch (IOException failure) {
                        throw new Failure("storage");
                    }
                    received += count;
                    if (received < size && received - saved >= CHECKPOINT_BYTES) {
                        checkpoint(output, received);
                        saved = received;
                    }
                    int now = percent(received);
                    if (now != last) {
                        progress.update("download", now);
                        last = now;
                    }
                }
                cancellation.check();
                // A body without Content-Length can also be too long. Keep the pre-request prefix.
                if (input.read() != -1) {
                    received = offset;
                    truncate(output, offset);
                    checkpoint(output, offset);
                    throw new Failure(offset == 0 ? "download_failed" : "resume_unavailable");
                }
            } finally {
                // Also keep data written since the last checkpoint on EOF, network error or cancellation.
                if (received > saved) checkpoint(output, received);
            }
        } finally {
            connection.disconnect();
        }
    }

    private static void truncate(RandomAccessFile output, long offset) throws Failure {
        try {
            output.setLength(offset);
            output.seek(offset);
        } catch (IOException failure) {
            throw new Failure("storage");
        }
    }

    private RandomAccessFile openSource() throws Failure {
        try {
            return new RandomAccessFile(source, "rw");
        } catch (IOException failure) {
            throw new Failure("storage");
        }
    }

    private HttpURLConnection connect(long offset, Cancellation cancellation) throws IOException, Failure {
        URL current = url; // Always resolve a fresh CDN URL, including when resuming.
        for (int redirects = 0; redirects <= 5; redirects++) {
            cancellation.check();
            if (!"https".equals(current.getProtocol())) throw new Failure("download_failed");
            HttpURLConnection connection = (HttpURLConnection) current.openConnection();
            connection.setConnectTimeout(TIMEOUT_MS);
            connection.setReadTimeout(TIMEOUT_MS);
            connection.setInstanceFollowRedirects(false);
            connection.setUseCaches(false);
            connection.setRequestProperty("Accept-Encoding", "identity");
            if (offset > 0) connection.setRequestProperty("Range", "bytes=" + offset + "-");
            boolean keep = false;
            try {
                int status = connection.getResponseCode();
                if (status == HttpURLConnection.HTTP_OK || status == HttpURLConnection.HTTP_PARTIAL || status == 416) {
                    validateResponse(connection, status, offset);
                    keep = true;
                    return connection;
                }
                String location = connection.getHeaderField("Location");
                if (status < 300 || status >= 400 || location == null) break;
                current = new URL(current, location);
            } finally {
                if (!keep) connection.disconnect();
            }
        }
        throw new Failure("download_failed");
    }

    private void validateResponse(HttpURLConnection connection, int status, long offset) throws Failure {
        String error = offset > 0 ? "resume_unavailable" : "download_failed";
        String encoding = connection.getHeaderField("Content-Encoding");
        if (encoding != null && !encoding.trim().equalsIgnoreCase("identity")) throw new Failure(error);
        try {
            String range = connection.getHeaderField("Content-Range");
            if (offset > 0) {
                Matcher match = CONTENT_RANGE.matcher(range == null ? "" : range.trim());
                if (status != HttpURLConnection.HTTP_PARTIAL || !match.matches() ||
                        Long.parseLong(match.group(1)) != offset ||
                        Long.parseLong(match.group(2)) != size - 1 || Long.parseLong(match.group(3)) != size) {
                    throw new Failure(error);
                }
            } else if (status != HttpURLConnection.HTTP_OK || range != null) {
                throw new Failure(error);
            }
            String length = connection.getHeaderField("Content-Length");
            if (length != null && Long.parseLong(length.trim()) != size - offset) throw new Failure(error);
        } catch (NumberFormatException invalidLength) {
            throw new Failure(error);
        }
    }

    private void verify(Cancellation cancellation, Progress progress) throws Failure {
        if (!source.isFile() || source.length() != size) throw new Failure("integrity");
        MessageDigest digest;
        try {
            digest = MessageDigest.getInstance("SHA-256");
        } catch (NoSuchAlgorithmException impossible) {
            throw new IllegalStateException(impossible);
        }
        progress.update("verify", 0);
        long received = 0;
        int last = 0;
        try (InputStream input = new FileInputStream(source)) {
            byte[] buffer = new byte[BUFFER_BYTES];
            int count;
            while ((count = input.read(buffer)) != -1) {
                cancellation.check();
                received += count;
                if (received > size) throw new Failure("integrity");
                digest.update(buffer, 0, count);
                int now = percent(received);
                if (now != last) {
                    progress.update("verify", now);
                    last = now;
                }
            }
        } catch (IOException failure) {
            throw new Failure("storage");
        }
        cancellation.check();
        if (received != size || !checksum.equals(hex(digest.digest()))) throw new Failure("integrity");
    }

    private void checkpoint(RandomAccessFile output, long received) throws Failure {
        File state = stateFile(source);
        File staging = stagingFile(source);
        try {
            output.getFD().sync();
            try (FileOutputStream stream = new FileOutputStream(staging);
                    DataOutputStream data = new DataOutputStream(stream)) {
                data.writeInt(STATE_VERSION);
                data.writeUTF(url.toExternalForm());
                data.writeLong(size);
                data.writeUTF(checksum);
                data.writeLong(received);
                data.flush();
                stream.getFD().sync();
            }
            if (!staging.renameTo(state)) throw new IOException("checkpoint rename");
            sync.sync(source.getParentFile());
        } catch (IOException failure) {
            throw new Failure("storage");
        } finally {
            staging.delete();
        }
    }

    static File readyFile(File directory, String id) {
        return new File(directory, "falcon3-" + id + "-tq1-v1.gguf");
    }

    private static File sourceFile(File directory, String id) {
        return new File(directory, "falcon3-" + id + ".download");
    }

    private static File preparedFile(File directory, String id) {
        return new File(directory, "falcon3-" + id + ".prepare");
    }

    static void discard(File directory, String id) throws Failure {
        discardSource(sourceFile(directory, id));
        delete(preparedFile(directory, id));
    }

    private static void discardSource(File source) throws Failure {
        delete(source);
        delete(stateFile(source));
        delete(stagingFile(source));
    }

    static void delete(File file) throws Failure {
        if (file.exists() && !file.delete()) throw new Failure("storage");
    }

    private static File stateFile(File source) { return new File(source.getPath() + ".state"); }
    private static File stagingFile(File source) { return new File(source.getPath() + ".state.tmp"); }
    private int percent(long bytes) { return (int) (bytes * 100 / size); }

    private static String hex(byte[] values) {
        final String digits = "0123456789abcdef";
        StringBuilder result = new StringBuilder(2 * values.length);
        for (byte value : values) {
            result.append(digits.charAt((value & 0xff) >>> 4)).append(digits.charAt(value & 15));
        }
        return result.toString();
    }
}
