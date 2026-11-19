-keepclasseswithmembernames class com.orbitapp.local_models.OrbitLocalModelsPlugin {
    native <methods>;
}
# JNI looks up this callback by name, including in minified APKs.
-keepclassmembers class com.orbitapp.local_models.OrbitLocalModelsPlugin$Job {
    void onProgress(int);
    void onToken(byte[]);
}
