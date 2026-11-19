#include "falcon.h"
#include <jni.h>

namespace {
std::atomic_bool &job(jlong handle) {
    return *reinterpret_cast<std::atomic_bool *>(handle);
}

std::string from_java_path(JNIEnv *env, jstring value) {
    const char *chars = env->GetStringUTFChars(value, nullptr);
    if (!chars) return {};
    std::string result(chars);
    env->ReleaseStringUTFChars(value, chars);
    return result;
}

std::string from_bytes(JNIEnv *env, jbyteArray value) {
    std::string result(env->GetArrayLength(value), '\0');
    env->GetByteArrayRegion(value, 0, result.size(), reinterpret_cast<jbyte *>(result.data()));
    return result;
}
}  // namespace

extern "C" JNIEXPORT jlong JNICALL
Java_com_orbitapp_local_1models_OrbitLocalModelsPlugin_createJob(JNIEnv *, jclass) {
    return reinterpret_cast<jlong>(new std::atomic_bool(false));
}

extern "C" JNIEXPORT void JNICALL
Java_com_orbitapp_local_1models_OrbitLocalModelsPlugin_cancelJob(JNIEnv *, jclass, jlong handle) {
    job(handle).store(true, std::memory_order_relaxed);
}

extern "C" JNIEXPORT void JNICALL
Java_com_orbitapp_local_1models_OrbitLocalModelsPlugin_freeJob(JNIEnv *, jclass, jlong handle) {
    delete &job(handle);
}

extern "C" JNIEXPORT jstring JNICALL
Java_com_orbitapp_local_1models_OrbitLocalModelsPlugin_prepare(
        JNIEnv *env, jclass, jlong handle, jstring source, jstring target, jobject callbacks) {
    const jclass cls = env->GetObjectClass(callbacks);
    const jmethodID progress = env->GetMethodID(cls, "onProgress", "(I)V");
    if (!progress) return nullptr; // JNI exception is pending
    const char *error = orbit::repack_falcon(from_java_path(env, source), from_java_path(env, target),
        job(handle), [&](int percent) {
            env->CallVoidMethod(callbacks, progress, jint(percent));
            if (env->ExceptionCheck()) job(handle).store(true);
        });
    return error && !env->ExceptionCheck() ? env->NewStringUTF(error) : nullptr;
}

extern "C" JNIEXPORT jstring JNICALL
Java_com_orbitapp_local_1models_OrbitLocalModelsPlugin_generate(
        JNIEnv *env, jclass, jlong handle, jstring model, jbyteArray prompt, jobjectArray history,
        jobject callbacks) {
    const jclass cls = env->GetObjectClass(callbacks);
    const jmethodID token = env->GetMethodID(cls, "onToken", "([B)V");
    if (!token) return nullptr;
    std::vector<std::string> messages;
    const auto count = env->GetArrayLength(history);
    for (jsize i = 0; i < count; ++i) {
        auto bytes = static_cast<jbyteArray>(env->GetObjectArrayElement(history, i));
        messages.push_back(from_bytes(env, bytes));
        env->DeleteLocalRef(bytes);
    }
    const char *error = orbit::generate_falcon(from_java_path(env, model), from_bytes(env, prompt),
        messages, job(handle), [&](const char *bytes, int length) {
            const jbyteArray value = env->NewByteArray(length);
            if (value) {
                env->SetByteArrayRegion(value, 0, length, reinterpret_cast<const jbyte *>(bytes));
                if (!env->ExceptionCheck()) env->CallVoidMethod(callbacks, token, value);
                env->DeleteLocalRef(value);
            }
            if (env->ExceptionCheck()) job(handle).store(true);
        });
    return error && !env->ExceptionCheck() ? env->NewStringUTF(error) : nullptr;
}
