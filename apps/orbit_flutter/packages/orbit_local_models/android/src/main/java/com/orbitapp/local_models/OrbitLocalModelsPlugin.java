package com.orbitapp.local_models;

import android.content.Context;
import android.os.Build;
import android.os.Handler;
import android.os.Looper;
import android.os.Process;
import android.os.StatFs;
import android.system.ErrnoException;
import android.system.Os;
import android.system.OsConstants;

import java.io.File;
import java.io.FileDescriptor;
import java.io.IOException;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

import com.orbitapp.local_models.ResumableModelInstall.Failure;

import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;

/** Owns private model files and serializes native work away from the UI thread. */
public final class OrbitLocalModelsPlugin implements FlutterPlugin, MethodChannel.MethodCallHandler {
    private static final String[] MODELS = {"3b", "7b", "10b"};
    private static final boolean NATIVE_AVAILABLE = loadLibrary();
    private static final int MAX_TEXT_BYTES = 16384;
    // Serialize access to the private files even if Flutter recreates the engine.
    private static final ExecutorService WORKER = Executors.newSingleThreadExecutor();

    private final Handler main = new Handler(Looper.getMainLooper());
    private MethodChannel channel;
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
        channel = new MethodChannel(binding.getBinaryMessenger(), "orbit/local_models");
        channel.setMethodCallHandler(this);
    }

    @Override
    public void onDetachedFromEngine(FlutterPluginBinding binding) {
        if (active != null) active.cancel();
        channel.setMethodCallHandler(null);
        channel = null;
    }

    @Override
    public void onMethodCall(MethodCall call, MethodChannel.Result reply) {
        String method = call.method;
        if (method.equals("status")) {
            if (!NATIVE_AVAILABLE) reply.success(null);
            else fileOperation(reply, () -> status(call.arguments));
            return;
        }
        if (method.equals("cancel")) {
            Number request = call.argument("job");
            if (active != null && request != null && active.request == request.longValue()) active.cancel();
            reply.success(null);
            return;
        }
        if (!method.equals("install") && !method.equals("remove") &&
                !method.equals("discardDownload") && !method.equals("generate")) {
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
        if (method.equals("remove") || method.equals("discardDownload")) {
            fileOperation(reply, () -> {
                if (method.equals("remove")) {
                    File model = modelFile(id);
                    if (model.exists() && !model.delete()) throw new Failure("storage");
                } else {
                    ResumableModelInstall.discard(directory, id);
                }
                return null;
            });
            return;
        }
        Number request = call.argument("job");
        if (request == null) {
            reply.error("invalid_model", null, null);
            return;
        }
        Job job = new Job(request.longValue(), channel);
        active = job;
        WORKER.execute(() -> {
            String error = null;
            try {
                job.requireRunning();
                if (method.equals("install")) install(call, id, job);
                else answer(call, id, job);
            } catch (Failure failure) {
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

    private interface FileOperation { Object run() throws Failure; }

    private void fileOperation(MethodChannel.Result reply, FileOperation operation) {
        MethodChannel target = channel;
        WORKER.execute(() -> {
            try {
                Object result = operation.run();
                main.post(() -> { if (channel == target) reply.success(result); });
            } catch (Failure failure) {
                main.post(() -> { if (channel == target) reply.error(failure.code, null, null); });
            }
        });
    }

    private File modelFile(String id) { return ResumableModelInstall.readyFile(directory, id); }

    private ResumableModelInstall installationFor(String id, Object arguments) throws Failure {
        if (!(arguments instanceof Map<?, ?>)) throw new Failure("invalid_model");
        Map<?, ?> args = (Map<?, ?>) arguments;
        Object urlValue = args.get("url");
        Object checksumValue = args.get("sha256");
        Object sizeValue = args.get("bytes");
        if (!Arrays.asList(MODELS).contains(id) || !(urlValue instanceof String) ||
                !(checksumValue instanceof String) || !(sizeValue instanceof Number)) {
            throw new Failure("invalid_model");
        }
        String url = (String) urlValue;
        String checksum = (String) checksumValue;
        long size = ((Number) sizeValue).longValue();
        String prefix = "https://huggingface.co/tiiuae/Falcon3-" + id.replace('b', 'B') +
                "-Instruct-1.58bit-GGUF/resolve/";
        if (!url.startsWith(prefix) || !url.substring(prefix.length()).matches("[a-f0-9]{40}/ggml-model-i2_s\\.gguf") ||
                !checksum.matches("[a-f0-9]{64}") || size <= 0 || size > 5000000000L) {
            throw new Failure("invalid_model");
        }
        try {
            return new ResumableModelInstall(directory, id, new URL(url), size, checksum,
                    OrbitLocalModelsPlugin::syncDirectory);
        } catch (IOException invalidUrl) {
            throw new Failure("invalid_model");
        }
    }

    private Map<String, Object> status(Object arguments) throws Failure {
        if (!(arguments instanceof List<?>)) throw new Failure("invalid_model");
        List<String> installed = new ArrayList<>();
        Map<String, Object> downloads = new HashMap<>();
        for (Object value : (List<?>) arguments) {
            if (!(value instanceof Map<?, ?>)) throw new Failure("invalid_model");
            Object model = ((Map<?, ?>) value).get("model");
            if (!(model instanceof String)) throw new Failure("invalid_model");
            String id = (String) model;
            ResumableModelInstall installation = installationFor(id, value);
            installation.cleanUpAfterInterruption();
            if (installation.installed()) {
                installed.add(id);
            } else {
                ResumableModelInstall.Partial partial = installation.partial();
                if (partial == null) continue;
                Map<String, Object> state = new HashMap<>();
                state.put("bytes", partial.bytes);
                state.put("incompatible", partial.incompatible);
                downloads.put(id, state);
            }
        }
        Map<String, Object> result = new HashMap<>();
        result.put("installed", installed);
        result.put("downloads", downloads);
        return result;
    }

    private void install(MethodCall call, String id, Job job) throws IOException, Failure {
        installationFor(id, call.arguments).install(job::requireRunning, job::progress,
                folder -> new StatFs(folder.getAbsolutePath()).getAvailableBytes(),
                (source, prepared) -> {
                    String error = prepare(job.handle, source.getAbsolutePath(), prepared.getAbsolutePath(), job);
                    if (error != null) throw new Failure(error);
                });
    }

    private static void syncDirectory(File directory) throws IOException {
        try {
            // The public Android SDK can open the directory read-only for fsync.
            FileDescriptor handle = Os.open(directory.getAbsolutePath(), OsConstants.O_RDONLY, 0);
            try {
                Os.fsync(handle);
            } finally {
                Os.close(handle);
            }
        } catch (ErrnoException error) {
            throw new IOException(error);
        }
    }

    private void answer(MethodCall call, String id, Job job) throws Failure {
        File file = modelFile(id);
        if (!file.isFile()) throw new Failure("load_failed");
        String prompt = call.argument("prompt");
        List<String> turns = call.argument("history");
        if (prompt == null || turns == null || turns.size() > 8 || turns.size() % 2 != 0) {
            throw new Failure("generate_failed");
        }
        byte[] text = encode(prompt);
        byte[][] history = new byte[turns.size()][];
        for (int i = 0; i < history.length; i++) history[i] = encode(turns.get(i));
        job.requireRunning();
        String error = generate(job.handle, file.getAbsolutePath(), text, history, job);
        if (error != null) throw new Failure(error);
    }

    private static byte[] encode(String text) throws Failure {
        if (text.length() > MAX_TEXT_BYTES) throw new Failure("context_limit");
        byte[] bytes = text.getBytes(StandardCharsets.UTF_8);
        if (bytes.length > MAX_TEXT_BYTES) throw new Failure("context_limit");
        return bytes;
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
        void requireRunning() throws Failure {
            if (cancelled) throw new Failure("cancelled");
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
