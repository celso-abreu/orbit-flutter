package com.orbitapp.local_models;

import android.content.Context;
import android.os.Build;
import android.os.Handler;
import android.os.Looper;
import android.os.Process;
import android.os.StatFs;

import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.RandomAccessFile;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;

/** Owns private model files and serializes native work away from the UI thread. */
public final class OrbitLocalModelsPlugin implements FlutterPlugin, MethodChannel.MethodCallHandler {
    private static final String[] MODELS = {"3b", "7b", "10b"};
    private static final boolean NATIVE_AVAILABLE = loadLibrary();
    private static final int READ_TIMEOUT_MS = 30000;
    private static final int MAX_TEXT_BYTES = 16384;

    private final Handler main = new Handler(Looper.getMainLooper());
    private MethodChannel channel;
    private ExecutorService worker;
    private File directory;
    private Job active;

    private static boolean loadLibrary() {
        if (!Process.is64Bit() || !Arrays.asList(Build.SUPPORTED_64_BIT_ABIS).contains("arm64-v8a")) {
            return false;
        }
        try {
            System.loadLibrary("orbit_local_models");
            return true;
        } catch (UnsatisfiedLinkError unavailable) {
            return false;
        }
    }

    @Override
    public void onAttachedToEngine(FlutterPluginBinding binding) {
        Context context = binding.getApplicationContext();
        directory = new File(context.getNoBackupFilesDir(), "orbit-models");
        worker = Executors.newSingleThreadExecutor();
        channel = new MethodChannel(binding.getBinaryMessenger(), "orbit/local_models");
        channel.setMethodCallHandler(this);
    }

    @Override
    public void onDetachedFromEngine(FlutterPluginBinding binding) {
        if (active != null) active.cancel();
        worker.shutdown();
        channel.setMethodCallHandler(null);
        channel = null;
    }

    @Override
    public void onMethodCall(MethodCall call, MethodChannel.Result reply) {
        String method = call.method;
        if (method.equals("installed")) {
            if (!NATIVE_AVAILABLE) {
                reply.success(null);
                return;
            }
            List<String> ids = new ArrayList<>();
            for (String id : MODELS) {
                if (modelFile(id).length() > 0) ids.add(id);
                if (active == null) {
                    // A killed app may leave multi-GB files behind. They are never selectable.
                    temporary(id, ".download").delete();
                    temporary(id, ".prepare").delete();
                }
            }
            reply.success(ids);
            return;
        }
        if (method.equals("cancel")) {
            Number request = call.argument("job");
            if (active != null && request != null && active.request == request.longValue()) active.cancel();
            reply.success(null);
            return;
        }
        if (!method.equals("install") && !method.equals("remove") && !method.equals("generate")) {
            reply.notImplemented();
            return;
        }
        if (!NATIVE_AVAILABLE) {
            reply.error("unsupported", null, null);
            return;
        }
        if (active != null) {
            reply.error("busy", null, null);
            return;
        }
        String id = call.argument("model");
        if (!Arrays.asList(MODELS).contains(id)) {
            reply.error("invalid_model", null, null);
            return;
        }
        if (method.equals("remove")) {
            File model = modelFile(id);
            if (!model.exists() || model.delete()) reply.success(null);
            else reply.error("storage", null, null);
            return;
        }
        Number request = call.argument("job");
        if (request == null) {
            reply.error("invalid_model", null, null);
            return;
        }
        Job job = new Job(request.longValue(), channel);
        active = job;
        worker.execute(() -> {
            String error = null;
            try {
                job.requireRunning();
                if (method.equals("install")) install(call, id, job);
                else answer(call, id, job);
            } catch (ModelFailure failure) {
                error = failure.code;
            } catch (Exception failure) {
                error = method.equals("install") ? "download_failed" : "generate_failed";
            }
            final String result = error;
            main.post(() -> {
                freeJob(job.handle);
                if (active == job) active = null;
                if (channel != job.target) return;
                if (result == null) reply.success(null);
                else reply.error(job.cancelled ? "cancelled" : result, null, null);
            });
        });
    }

    private File modelFile(String id) {
        return new File(directory, "falcon3-" + id + "-tq1-v1.gguf");
    }

    private File temporary(String id, String suffix) {
        return new File(directory, "falcon3-" + id + suffix);
    }

    private void install(MethodCall call, String id, Job job) throws Exception {
        String url = call.argument("url");
        String checksum = call.argument("sha256");
        Number downloadBytes = call.argument("bytes");
        String prefix = "https://huggingface.co/tiiuae/Falcon3-" + id.replace('b', 'B') +
                "-Instruct-1.58bit-GGUF/resolve/";
        if (url == null || !url.startsWith(prefix) ||
                !url.substring(prefix.length()).matches("[a-f0-9]{40}/ggml-model-i2_s\\.gguf") ||
                checksum == null || !checksum.matches("[a-f0-9]{64}") || downloadBytes == null ||
                downloadBytes.longValue() <= 0 || downloadBytes.longValue() > 5000000000L) {
            throw new ModelFailure("invalid_model");
        }
        File installed = modelFile(id);
        if (installed.isFile()) return;
        if (!directory.isDirectory() && !directory.mkdirs()) throw new ModelFailure("storage");
        File source = temporary(id, ".download");
        File prepared = temporary(id, ".prepare");
        try {
            source.delete();
            prepared.delete();
            long size = downloadBytes.longValue();
            if (new StatFs(directory.getAbsolutePath()).getAvailableBytes() < 2 * size + 64000000L) {
                throw new ModelFailure("no_space");
            }
            download(new URL(url), size, checksum, source, job);
            job.requireRunning();
            job.onProgress(0);
            String error = prepare(job.handle, source.getAbsolutePath(), prepared.getAbsolutePath(), job);
            if (error != null) throw new ModelFailure(error);
            try (RandomAccessFile output = new RandomAccessFile(prepared, "rw")) {
                if (output.length() == 0) throw new ModelFailure("prepare_failed");
                output.getFD().sync();
            } catch (IOException failure) {
                throw new ModelFailure("storage");
            }
            job.requireRunning();
            // Both paths are in the same app-private directory; never expose a partial file.
            if (!prepared.renameTo(installed)) throw new ModelFailure("storage");
        } finally {
            source.delete();
            prepared.delete();
        }
    }

    private static HttpURLConnection connect(URL url, Job job) throws IOException, ModelFailure {
        for (int redirects = 0; redirects <= 5; redirects++) {
            job.requireRunning();
            if (!"https".equals(url.getProtocol())) throw new ModelFailure("download_failed");
            HttpURLConnection connection = (HttpURLConnection) url.openConnection();
            connection.setConnectTimeout(READ_TIMEOUT_MS);
            connection.setReadTimeout(READ_TIMEOUT_MS);
            connection.setInstanceFollowRedirects(false);
            connection.setRequestProperty("Accept-Encoding", "identity");
            boolean open = false;
            try {
                int status = connection.getResponseCode();
                if (status == HttpURLConnection.HTTP_OK) {
                    open = true;
                    return connection;
                }
                String location = connection.getHeaderField("Location");
                if (status < 300 || status >= 400 || location == null) break;
                // Hugging Face redirects this file to its CDN.
                url = new URL(url, location);
            } finally {
                if (!open) connection.disconnect();
            }
        }
        throw new ModelFailure("download_failed");
    }

    private static void download(URL url, long size, String checksum, File source, Job job) throws Exception {
        MessageDigest digest = MessageDigest.getInstance("SHA-256");
        HttpURLConnection connection = connect(url, job);
        try (InputStream input = connection.getInputStream(); FileOutputStream output = new FileOutputStream(source)) {
            byte[] buffer = new byte[1024 * 1024];
            long received = 0;
            int last = -1;
            int count;
            while (true) {
                job.requireRunning();
                count = input.read(buffer);
                if (count == -1) break;
                job.requireRunning();
                received += count;
                if (received > size) throw new ModelFailure("integrity");
                try {
                    output.write(buffer, 0, count);
                } catch (IOException failure) {
                    throw new ModelFailure("storage");
                }
                digest.update(buffer, 0, count);
                int percent = (int) (received * 100 / size);
                if (percent != last) {
                    job.progress("download", percent);
                    last = percent;
                }
            }
            if (received != size || !checksum.equals(hex(digest.digest()))) {
                throw new ModelFailure("integrity");
            }
        } finally {
            connection.disconnect();
        }
    }

    private static String hex(byte[] values) {
        final String digits = "0123456789abcdef";
        StringBuilder result = new StringBuilder(2 * values.length);
        for (byte value : values) {
            result.append(digits.charAt((value & 0xff) >>> 4)).append(digits.charAt(value & 15));
        }
        return result.toString();
    }

    private void answer(MethodCall call, String id, Job job) throws ModelFailure {
        File file = modelFile(id);
        if (!file.isFile()) throw new ModelFailure("load_failed");
        String prompt = call.argument("prompt");
        List<String> turns = call.argument("history");
        if (prompt == null || turns == null || turns.size() > 8 || turns.size() % 2 != 0) {
            throw new ModelFailure("generate_failed");
        }
        byte[] text = encode(prompt);
        byte[][] history = new byte[turns.size()][];
        for (int i = 0; i < history.length; i++) history[i] = encode(turns.get(i));
        job.requireRunning();
        String error = generate(job.handle, file.getAbsolutePath(), text, history, job);
        if (error != null) throw new ModelFailure(error);
    }

    private static byte[] encode(String text) throws ModelFailure {
        if (text.length() > MAX_TEXT_BYTES) throw new ModelFailure("context_limit");
        byte[] bytes = text.getBytes(StandardCharsets.UTF_8);
        if (bytes.length > MAX_TEXT_BYTES) throw new ModelFailure("context_limit");
        return bytes;
    }

    private static final class ModelFailure extends Exception {
        final String code;
        ModelFailure(String code) { this.code = code; }
    }

    private final class Job {
        final long handle = createJob();
        final long request;
        final MethodChannel target;
        volatile boolean cancelled;

        Job(long request, MethodChannel target) {
            this.request = request;
            this.target = target;
        }
        void requireRunning() throws ModelFailure {
            if (cancelled) throw new ModelFailure("cancelled");
        }
        void cancel() {
            cancelled = true;
            cancelJob(handle);
        }
        void progress(String stage, int percent) {
            Map<String, Object> event = new HashMap<>();
            event.put("stage", stage);
            event.put("percent", percent);
            emit(event);
        }
        private void emit(Map<String, Object> event) {
            event.put("job", request);
            main.post(() -> {
                if (channel == target && !cancelled) target.invokeMethod("event", event);
            });
        }
        @SuppressWarnings("unused") // JNI callback
        private void onProgress(int percent) { progress("prepare", percent); }
        @SuppressWarnings("unused") // JNI callback (bytes preserve split UTF-8 characters)
        private void onToken(byte[] bytes) {
            Map<String, Object> event = new HashMap<>();
            event.put("token", bytes);
            emit(event);
        }
    }

    private static native long createJob();
    private static native void cancelJob(long handle);
    private static native void freeJob(long handle);
    private static native String prepare(long handle, String source, String target, Job callbacks);
    private static native String generate(long handle, String file, byte[] prompt, byte[][] history, Job callbacks);
}
