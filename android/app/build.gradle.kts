// android/app/build.gradle.kts — App module (IDs set to old value)

plugins {
    id("com.android.application")
    kotlin("android")
    id("dev.flutter.flutter-gradle-plugin")
}

import java.util.Properties

val keystorePropsFile = rootProject.file("key.properties")
val keystoreProps = Properties().apply {
    if (keystorePropsFile.exists()) load(keystorePropsFile.inputStream())
}

android {
    // ← 舊版的 namespace
    namespace = "com.ilovetogether.kasih_cross_lingual_app"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    defaultConfig {
        // ← 舊版的 applicationId
        applicationId = "com.ilovetogether.kasih_cross_lingual_app"
        minSdk = 24
        targetSdk = 36
        versionCode = 49
        versionName = "3.0.0"

        multiDexEnabled = true
        vectorDrawables.useSupportLibrary = true
    }

    // Release 簽名（讀取 key.properties）
    signingConfigs {
        create("release") {
            val storePath = (keystoreProps["storeFile"] as String?) ?: "../app/upload-keystore.jks"
            storeFile = file(storePath)
            storePassword = keystoreProps["storePassword"] as String?
            keyAlias = (keystoreProps["keyAlias"] as String?) ?: "upload"
            keyPassword = keystoreProps["keyPassword"] as String?
            enableV3Signing = true
            enableV4Signing = true
        }
    }

    buildTypes {
        getByName("release") {
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
            if (keystorePropsFile.exists()) {
                signingConfig = signingConfigs.getByName("release")
            }
            // 舊版有開 ndk debug 符號與 abi 過濾，這裡用 kts 寫法保留
            ndk {
                debugSymbolLevel = "SYMBOL_TABLE"
                abiFilters += listOf("arm64-v8a", "armeabi-v7a")
            }
        }
        getByName("debug") { /* 預設 debug key */ }
    }

    // 鎖定 Java/Kotlin 17（解掉 1.8 的過時警告）
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    kotlinOptions { jvmTarget = "17" }
    java { toolchain { languageVersion.set(JavaLanguageVersion.of(17)) } }

    // 舊版的 packagingOptions（libc++_shared.so 衝突）用 AGP 8 kts 寫法
    packaging {
        // 如果曾經有 META-INF 警告可保留這組 exclude；可不需要也能移除
        resources {
            excludes += setOf(
                "META-INF/DEPENDENCIES",
                "META-INF/AL2.0",
                "META-INF/LGPL2.1",
                "META-INF/LICENSE*"
            )
        }
        // 針對 JNI so 檔的 pickFirsts（舊版是 packagingOptions.pickFirst）
        jniLibs {
            pickFirsts += listOf(
                "lib/x86/libc++_shared.so",
                "lib/x86_64/libc++_shared.so",
                "lib/armeabi-v7a/libc++_shared.so",
                "lib/arm64-v8a/libc++_shared.so"
            )
        }
    }
}

flutter { source = "../.." }

dependencies {
    implementation(platform("org.jetbrains.kotlin:kotlin-bom"))
    implementation("androidx.core:core-ktx:1.13.1")
    implementation("androidx.appcompat:appcompat:1.7.0")
    implementation("com.google.android.material:material:1.12.0")

    // 舊版用的是 support:multidex；在 AndroidX 下請改成這個
    implementation("androidx.multidex:multidex:2.0.1")

    // 保留你舊版的 Play Integrity 依賴版本
    implementation("com.google.android.play:integrity:1.1.0")
}
