# ProGuard / R8 rules for Pew Pew Space Shoot Shoot (Android TWA)
# Preserve Trusted Web Activity entry points and Custom Tabs bindings.

-keep class com.google.androidbrowserhelper.trusted.** { *; }
-keep class androidx.browser.trusted.** { *; }
-keep class androidx.browser.customtabs.** { *; }
-keep class androidx.core.content.FileProvider { *; }

-dontwarn com.google.androidbrowserhelper.**
