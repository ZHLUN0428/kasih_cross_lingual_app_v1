plugins {
    id("com.android.application")
    id("kotlin-android")
    // Flutter Gradle Plugin 必須在 Android 與 Kotlin 插件之後
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.kasih_cross_lingual_app"
    compileSdk = 36   // ✅ Android 15 (API 35) // 16 (API 36), for plugin compatibility
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17  // ✅ 對應 JDK 17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = "17"  // ✅ Kotlin JVM Target 17
    }

    defaultConfig {
        applicationId = "com.example.kasih_cross_lingual_app"
        minSdk = 24       // ✅ 建議至少 Android 7.0 (API 24)
        targetSdk = 35    // ✅ Android 15
        versionCode = 1
        versionName = "1.0.0"
    }

    buildTypes {
        getByName("release") {
            isMinifyEnabled = true
            isShrinkResources = true    // ✅ 要搭配 minify
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }
}

flutter {
    source = "../.."
}
