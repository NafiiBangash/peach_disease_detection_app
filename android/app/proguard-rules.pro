# Keep TensorFlow Lite classes
-keep class org.tensorflow.** { *; }
-dontwarn org.tensorflow.**

# Keep GPU delegate classes
-keep class org.tensorflow.lite.gpu.** { *; }

# Optional: Keep NNAPI delegate classes if used
-keep class org.tensorflow.lite.nnapi.** { *; }
