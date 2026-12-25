# android/app/proguard-rules.pro
# Aturan R8 / ProGuard untuk Lacak Receh (Flutter)

# 1. Flutter Engine & Plugin
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# 2. MainActivity Lacak Receh
-keep class com.rudipoint.lacakreceh.MainActivity { *; }

# 3. Informasi baris untuk debugging crash di Play Console
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile

# 4. Abaikan peringatan Play Core / deferred components
-dontwarn com.google.android.play.core.**

# 5. Pertahankan anotasi umum untuk plugin/serialization
-keepattributes *Annotation*
