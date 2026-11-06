# Razorpay ships its own classes and reflects over them, so R8 must not rename
# or strip them. Without these rules the checkout screen crashes in release.
-keep class com.razorpay.** { *; }
-keepclasseswithmembers class * {
    public void onPayment*(...);
}
-dontwarn com.razorpay.**

# proguard.annotation.* is referenced by Razorpay but not shipped with it.
-dontwarn proguard.annotation.Keep
-dontwarn proguard.annotation.KeepClassMembers
