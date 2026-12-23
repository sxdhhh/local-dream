# ===========================================================================
# Local Dream · R8 加固与优化规则（release 构建）
# ---------------------------------------------------------------------------
# 目标：
#   1) 全量语义混淆：类/字段/方法名打乱，包结构压平到单一 'a' 包；
#   2) 保留运行时按名字反射查找的成员（Room 生成类、Cropify 委托字段、枚举常量）；
#   3) 保留行号、抹掉源文件名，便于崩溃排查且不暴露工程结构；
#   4) 补齐第三方库的 dontwarn，保证 R8 full mode 下能顺利出包。
# ===========================================================================

# ---- 1. 混淆 / 优化强度 ----
-repackageclasses 'a'
-allowaccessmodification
-mergeinterfacesaggressively
-overloadaggressively
-optimizationpasses 5

# ---- 2. 调试信息 ----
-keepattributes SourceFile,LineNumberTable,Exceptions,InnerClasses,EnclosingMethod,AnnotationDefault,Signature
-renamesourcefileattribute S

# ---- 3. 枚举：SharedPreferences / JSON 里按 name() 存取，常量名必须保真 ----
-keepclassmembers enum * {
    <fields>;
    public static **[] values();
    public static ** valueOf(java.lang.String);
}

# ---- 4. Room：运行时按 "类名_Impl" 反射生成实现 ----
-keep class * extends androidx.room.RoomDatabase { <init>(); }
-keep class io.github.xororz.localdream.data.db.** { *; }
-keep class androidx.room.** { *; }
-dontwarn androidx.room.paging.**

# ---- 5. Cropify：CropImageScreen 反射读取 frameRect$ / imageRect$ 委托字段 ----
-keep class io.moyuru.cropify.** { *; }
-keepclassmembers class io.moyuru.cropify.** { <fields>; }

# ---- 6. 组件与入口（manifest 里的相对类名） ----
-keep class io.github.xororz.localdream.LocalDreamApplication { *; }
-keep class io.github.xororz.localdream.MainActivity { *; }
-keep class io.github.xororz.localdream.service.** { *; }

# ---- 7. Kotlin / 协程 / Compose ----
-keep class kotlin.Metadata { *; }
-keep class kotlin.coroutines.** { *; }
-dontwarn kotlinx.coroutines.**
-dontwarn androidx.compose.**

# ---- 8. OkHttp / Coil / 可选 TLS 实现 ----
-dontwarn okhttp3.**
-dontwarn okio.**
-dontwarn coil.**
-dontwarn org.conscrypt.**
-dontwarn org.bouncycastle.**
-dontwarn org.openjsse.**

# ---- 9. 序列化与 Parcelable ----
-keep class * implements android.os.Parcelable {
    public static final ** CREATOR;
}
-keepnames class * implements java.io.Serializable

# ---- 10. 第三方 SDK 噪声 ----
-dontwarn org.jetbrains.annotations.**
-dontwarn javax.annotation.**
-dontwarn android.support.**