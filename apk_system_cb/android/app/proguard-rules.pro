# ML Kit Core & Dependency Injection Keep Rules
-keep class com.google.mlkit.** { *; }
-keep interface com.google.mlkit.** { *; }
-keepclassmembers class com.google.mlkit.** { *; }

-keep class com.google.android.gms.internal.mlkit_** { *; }
-keep interface com.google.android.gms.internal.mlkit_** { *; }
-keepclassmembers class com.google.android.gms.internal.mlkit_** { *; }

-keep class com.google.firebase.components.** { *; }
-keep interface com.google.firebase.components.** { *; }

# Ignore missing optional script recognizer references (Chinese, Japanese, Korean, Devanagari)
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**

# Syncfusion PDF, Image Picker & File Picker Keep Rules
-keep class com.syncfusion.** { *; }
-dontwarn com.syncfusion.**
-keep class io.flutter.plugins.imagepicker.** { *; }
-keep class com.mr.flutter.plugin.filepicker.** { *; }
