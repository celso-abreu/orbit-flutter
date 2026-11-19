package com.orbitapp.local_models;

import com.orbitapp.local_models.ResumableModelInstall.Failure;

import java.io.ByteArrayInputStream;
import java.io.DataOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.RandomAccessFile;
import java.net.HttpURLConnection;
import java.net.URL;
import java.net.URLStreamHandler;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardOpenOption;
import java.security.MessageDigest;
import java.util.ArrayDeque;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Comparator;
import java.util.HexFormat;
import java.util.List;
import java.util.Map;

/** Runs on JDK 17+, with synthetic bytes and no network or Android runtime. */
public final class ResumableModelInstallTest {
    private static final byte[] ORIGINAL = {7, 1, 3, 9, 2, 2, 4, 1, 6, 1, 3, 5};
    private static final byte[] READY = {3, 1, 4, 1};
    private static final int SAVED = 5;
    private static final long MARGIN = 64000000L;
    private static final ResumableModelInstall.Cancellation RUNNING = () -> { };
    private static final ResumableModelInstall.Progress QUIET = (stage, percent) -> { };
    private static final ResumableModelInstall.FreeSpace SPACE = folder -> Long.MAX_VALUE;
    private static final ResumableModelInstall.Convert NEVER_CONVERT = (source, target) -> {
        throw new AssertionError("unexpected conversion");
    };

    public static void main(String[] args) throws Exception {
        Path root = Files.createTempDirectory("orbit-model-install-");
        try {
            resumeAcrossRestart(root.resolve("resume"));
            rejectWrongResponses(root.resolve("responses"));
            refuseIncompatibleState(root.resolve("identity"));
            restartPreparationOffline(root.resolve("prepare"));
            rejectCorruptedCompleteFile(root.resolve("integrity"));
            useLongOffsetsAndSpace(root.resolve("long"));
            preserveSourceUntilPublished(root.resolve("publish"));
            System.out.println("7 model installation scenarios passed");
        } finally {
            try (var paths = Files.walk(root)) {
                for (Path path : paths.sorted(Comparator.reverseOrder()).toList()) Files.delete(path);
            }
        }
    }

    private static void resumeAcrossRestart(Path directory) throws Exception {
        Fixture f = new Fixture(directory);
        f.leavePartial(); // EOF before the expected size; the prefix is still usable.
        check(f.http.requests.get(0).range == null, "first request without a Range");
        Files.write(f.source, new byte[]{99, 99}, StandardOpenOption.APPEND);
        Files.write(f.prepared, new byte[]{99});

        ResumableModelInstall reopened = f.installation();
        reopened.cleanUpAfterInterruption();
        check(!Files.exists(f.prepared) && !reopened.installed(), "temporary output must not be selectable");
        check(reopened.partial().bytes == SAVED, "resume only the checkpointed prefix");
        check(f.http.requests.size() == 1, "no transfer during inventory");
        f.http.add(new Response(302, Map.of("Location", "https://cdn.invalid/fresh-link"), new byte[0]));
        f.http.add(range(SAVED, ORIGINAL.length - 1, ORIGINAL.length, f.remainder()));
        List<String> events = new ArrayList<>();
        reopened.install(RUNNING, (stage, percent) -> events.add(stage + ':' + percent), SPACE, (source, target) -> {
            check(source.toPath().equals(f.source) && target.toPath().equals(f.prepared), "only temporary paths");
            check(Arrays.equals(read(f.source), ORIGINAL), "resume reconstructs the exact source");
            check(!reopened.installed(), "not installed until conversion finishes");
            write(f.prepared, READY);
        });
        check(f.http.requests.get(1).range.equals("bytes=5-"), "request only the remainder");
        check(f.http.requests.get(2).range.equals("bytes=5-"), "keep the range across redirects");
        check(f.http.requests.get(2).url.getHost().equals("cdn.invalid"), "resolve a fresh CDN URL");
        check(events.get(0).equals("download:41") && events.contains("verify:100"), "resumed progress then verification");
        check(reopened.installed() && Arrays.equals(read(f.ready), READY), "publish only the complete prepared file");
        check(!Files.exists(f.source) && !Files.exists(f.state) && !Files.exists(f.prepared), "reclaim temporary storage");
    }

    private static void rejectWrongResponses(Path directory) throws Exception {
        Fixture f = new Fixture(directory);
        f.leavePartial();
        byte[] rest = f.remainder();
        for (Response response : List.of(
                full(ORIGINAL),
                new Response(416, Map.of(), new byte[0]),
                range(SAVED + 1, ORIGINAL.length - 1, ORIGINAL.length, rest),
                range(SAVED, ORIGINAL.length - 2, ORIGINAL.length, rest),
                range(SAVED, ORIGINAL.length - 1, ORIGINAL.length + 1, rest),
                new Response(206, Map.of(), rest),
                new Response(206, Map.of("Content-Range", "bytes 5-11/12", "Content-Length", "12"), rest),
                new Response(206, Map.of("Content-Range", "bytes 5-11/12", "Content-Encoding", "gzip"), rest))) {
            f.http.add(response);
            int reads = f.http.bodyReads;
            expect("resume_unavailable", () -> f.installation().install(RUNNING, QUIET, SPACE, NEVER_CONVERT));
            check(f.http.bodyReads == reads, "reject invalid headers before opening the body");
            f.checkPrefix();
        }
        f.http.add(new Response(206, Map.of("Content-Range", "bytes 5-11/12"), Arrays.copyOf(rest, rest.length + 1)));
        expect("resume_unavailable", () -> f.installation().install(RUNNING, QUIET, SPACE, NEVER_CONVERT));
        f.checkPrefix();

        f.http.add(new Response(302, Map.of("Location", "http://cdn.invalid/not-tls"), new byte[0]));
        expect("download_failed", () -> f.installation().install(RUNNING, QUIET, SPACE, NEVER_CONVERT));
        f.checkPrefix();
    }

    private static void refuseIncompatibleState(Path directory) throws Exception {
        Fixture f = new Fixture(directory);
        f.leavePartial();
        for (ResumableModelInstall incompatible : List.of(
                f.installation(f.http.url("/other-revision"), ORIGINAL.length, f.checksum, ignored -> { }),
                f.installation(f.url, ORIGINAL.length + 1L, f.checksum, ignored -> { }),
                f.installation(f.url, ORIGINAL.length, "b".repeat(64), ignored -> { }))) {
            check(incompatible.partial().incompatible, "bind URL, size and SHA-256");
            expect("resume_incompatible", () -> incompatible.install(RUNNING, QUIET, SPACE, NEVER_CONVERT));
            f.checkPrefix();
        }
        Files.delete(f.state); // Simulates a legacy download without provenance.
        check(f.installation().partial().incompatible, "unknown provenance is not resumable");
        expect("resume_incompatible", () -> f.installation().install(RUNNING, QUIET, SPACE, NEVER_CONVERT));
        check(Files.exists(f.source), "preserve the incompatible file until confirmed discard");
        Path other = ResumableModelInstall.readyFile(directory.toFile(), "7b").toPath();
        Files.write(other, READY);
        ResumableModelInstall.discard(directory.toFile(), "3b");
        check(f.installation().partial() == null && Arrays.equals(read(other), READY), "discard only the chosen download");
        check(f.http.requests.size() == 1, "never contact the origin for an incompatible partial");
    }

    private static void restartPreparationOffline(Path directory) throws Exception {
        Fixture f = new Fixture(directory);
        f.http.add(full(ORIGINAL));
        expect("cancelled", () -> f.installation().install(RUNNING, QUIET, SPACE, (source, target) -> {
            write(f.prepared, new byte[]{7});
            throw new Failure("cancelled");
        }));
        check(f.installation().partial().bytes == ORIGINAL.length, "cancelled preparation keeps the complete source");
        check(!f.installation().installed() && !Files.exists(f.prepared), "do not publish a cancelled preparation");
        Files.write(f.prepared, new byte[]{0}); // Emulates a process killed before cleanup.
        ResumableModelInstall offline = f.installation();
        offline.cleanUpAfterInterruption();
        check(!Files.exists(f.prepared), "clear stale conversion before retry");
        long required = ORIGINAL.length + MARGIN;
        expect("no_space", () -> offline.install(RUNNING, QUIET, folder -> required - 1, NEVER_CONVERT));
        check(offline.partial().bytes == ORIGINAL.length, "insufficient space must not remove the source");
        List<String> stages = new ArrayList<>();
        offline.install(RUNNING, (stage, percent) -> stages.add(stage), folder -> required, (source, target) -> {
            check(!Files.exists(f.prepared), "conversion starts fresh");
            write(f.prepared, READY);
        });
        check(stages.equals(List.of("verify", "verify", "prepare")), "verify the saved original, then prepare without download");
        check(offline.installed() && f.http.requests.size() == 1, "no network on offline retry");
    }

    private static void rejectCorruptedCompleteFile(Path directory) throws Exception {
        Fixture f = new Fixture(directory);
        f.http.add(full(ORIGINAL));
        expect("prepare_failed", () -> f.installation().install(RUNNING, QUIET, SPACE, (source, target) -> {
            throw new Failure("prepare_failed");
        }));
        Files.write(f.source, new byte[ORIGINAL.length]); // Correct size and checkpoint, incorrect digest.
        ResumableModelInstall reopened = f.installation();
        expect("integrity", () -> reopened.install(RUNNING, QUIET, SPACE, NEVER_CONVERT));
        check(!reopened.installed() && reopened.partial() == null, "reject and purge the corrupt original");
        check(f.http.requests.size() == 1, "offline revalidation never downloads on hash mismatch");
    }

    private static void useLongOffsetsAndSpace(Path directory) throws Exception {
        Fixture f = new Fixture(directory);
        Files.createDirectories(directory);
        long total = 3991393696L, offset = total - 7;
        try (RandomAccessFile source = new RandomAccessFile(f.source.toFile(), "rw")) {
            source.setLength(offset); // Sparse: the test never allocates or hashes gigabytes.
        }
        try (DataOutputStream out = new DataOutputStream(Files.newOutputStream(f.state))) {
            out.writeInt(1);
            out.writeUTF(f.url.toExternalForm());
            out.writeLong(total);
            out.writeUTF(f.checksum);
            out.writeLong(offset);
        }
        ResumableModelInstall large = f.installation(f.url, total, f.checksum, ignored -> { });
        check(large.partial().bytes == offset, "checkpoint supports more than 2 GiB");
        long required = total + 7 + MARGIN;
        expect("no_space", () -> large.install(RUNNING, QUIET, folder -> required - 1, NEVER_CONVERT));
        f.http.add(range(offset, total - 1, total, new byte[7]));
        boolean[] stop = {false};
        expect("cancelled", () -> large.install(() -> {
            if (stop[0]) throw new Failure("cancelled");
        }, (stage, percent) -> {
            if (stage.equals("verify")) stop[0] = true;
            else check(percent == 99 || percent == 100, "percentage uses long arithmetic");
        }, folder -> required, NEVER_CONVERT));
        check(f.http.requests.get(0).range.equals("bytes=" + offset + "-"), "range header uses 64-bit offset");
        check(large.partial().bytes == total && !large.installed(), "complete checkpoint survives cancellation in verify");
    }

    private static void preserveSourceUntilPublished(Path directory) throws Exception {
        Fixture f = new Fixture(directory);
        f.http.add(full(ORIGINAL));
        ResumableModelInstall first = f.installation(f.url, ORIGINAL.length, f.checksum, ignored -> {
            if (Files.exists(f.ready)) throw new IOException("failed to sync final directory entry");
        });
        first.install(RUNNING, QUIET, SPACE, (source, target) -> write(f.prepared, READY));
        check(first.installed() && Files.exists(f.source), "retain source if final rename is not synced yet");
        ResumableModelInstall reopened = f.installation();
        reopened.cleanUpAfterInterruption();
        check(reopened.installed() && !Files.exists(f.source), "reclaim storage once publish is durable");
        reopened.install(RUNNING, QUIET, SPACE, NEVER_CONVERT);
        check(Arrays.equals(read(f.ready), READY), "preserve the already installed model");
    }

    private static final class Fixture {
        final Path directory, source, state, prepared, ready;
        final HttpScript http = new HttpScript();
        final URL url;
        final String checksum;

        Fixture(Path directory) throws Exception {
            this.directory = directory;
            source = directory.resolve("falcon3-3b.download");
            state = directory.resolve("falcon3-3b.download.state");
            prepared = directory.resolve("falcon3-3b.prepare");
            ready = ResumableModelInstall.readyFile(directory.toFile(), "3b").toPath();
            url = http.url("/revision/weights.gguf");
            checksum = HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(ORIGINAL));
        }

        ResumableModelInstall installation() { return installation(url, ORIGINAL.length, checksum, ignored -> { }); }
        ResumableModelInstall installation(URL url, long bytes, String sha, ResumableModelInstall.DirectorySync sync) {
            return new ResumableModelInstall(directory.toFile(), "3b", url, bytes, sha, sync);
        }
        byte[] remainder() { return Arrays.copyOfRange(ORIGINAL, SAVED, ORIGINAL.length); }
        void leavePartial() throws Exception {
            http.add(new Response(200, Map.of("Content-Length", "12"), Arrays.copyOf(ORIGINAL, SAVED)));
            expect("download_failed", () -> installation().install(RUNNING, QUIET, SPACE, NEVER_CONVERT));
            checkPrefix();
        }
        void checkPrefix() {
            check(installation().partial().bytes == SAVED && Arrays.equals(read(source), Arrays.copyOf(ORIGINAL, SAVED)),
                    "the saved prefix must remain unchanged");
        }
    }

    private record Response(int code, Map<String, String> headers, byte[] bytes) { }
    private record Request(URL url, String range) { }

    private static Response full(byte[] bytes) {
        return new Response(200, Map.of("Content-Length", Integer.toString(bytes.length)), bytes);
    }
    private static Response range(long start, long end, long size, byte[] bytes) {
        return new Response(206, Map.of("Content-Range", "bytes " + start + "-" + end + "/" + size,
                "Content-Length", Integer.toString(bytes.length)), bytes);
    }

    private static final class HttpScript extends URLStreamHandler {
        final ArrayDeque<Response> responses = new ArrayDeque<>();
        final List<Request> requests = new ArrayList<>();
        int bodyReads;

        URL url(String path) throws IOException { return new URL(null, "https://origin.invalid" + path, this); }
        void add(Response response) { responses.add(response); }

        @Override protected HttpURLConnection openConnection(URL url) {
            Response response = responses.poll();
            check(response != null, "unexpected network request: " + url);
            return new HttpURLConnection(url) {
                @Override public void connect() { }
                @Override public void disconnect() { }
                @Override public boolean usingProxy() { return false; }
                @Override public int getResponseCode() {
                    check("identity".equals(getRequestProperty("Accept-Encoding")), "request uncompressed bytes");
                    requests.add(new Request(url, getRequestProperty("Range")));
                    return response.code;
                }
                @Override public String getHeaderField(String key) { return response.headers.get(key); }
                @Override public InputStream getInputStream() {
                    bodyReads++;
                    return new ByteArrayInputStream(response.bytes);
                }
            };
        }
    }

    private interface Attempt { void run() throws Exception; }

    private static void expect(String code, Attempt attempt) throws Exception {
        try {
            attempt.run();
        } catch (Failure failure) {
            if (failure.code.equals(code)) return;
            throw new AssertionError("expected " + code + ", got " + failure.code, failure);
        }
        throw new AssertionError("expected " + code);
    }

    private static byte[] read(Path path) {
        try { return Files.readAllBytes(path); } catch (IOException failure) { throw new AssertionError(failure); }
    }
    private static void write(Path path, byte[] bytes) {
        try { Files.write(path, bytes); } catch (IOException failure) { throw new AssertionError(failure); }
    }
    private static void check(boolean ok, String message) {
        if (!ok) throw new AssertionError(message);
    }
}
