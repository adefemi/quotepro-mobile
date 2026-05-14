# Flutter / Dart plugin entry points already keep themselves via consumer
# rules; this file only adds rules for libraries that need explicit keeps
# in release (R8 minification) builds.

# --- Sentry ---------------------------------------------------------------
-keep class io.sentry.** { *; }
-dontwarn io.sentry.**

# --- Google Sign-In / Play Services --------------------------------------
-keep class com.google.android.gms.auth.** { *; }
-keep class com.google.android.gms.common.** { *; }
-dontwarn com.google.android.gms.**

# --- Firebase / FCM ------------------------------------------------------
-keep class com.google.firebase.** { *; }
-keep class com.google.android.gms.measurement.** { *; }
-dontwarn com.google.firebase.**

# --- Hive (uses reflection on registered TypeAdapters) -------------------
-keep class * extends io.hive.** { *; }

# --- Keep generated json_serializable / freezed Dart factories ----------
# Dart code is AOT compiled to native; this is a defensive no-op for any
# Java bridges that reference Dart entrypoints by name.
-keepattributes *Annotation*,Signature,InnerClasses,EnclosingMethod

# --- Flutter local notifications & permission_handler reflection --------
-keep class com.dexterous.** { *; }
-keep class com.baseflow.permissionhandler.** { *; }
-dontwarn com.dexterous.**
-dontwarn com.baseflow.permissionhandler.**
