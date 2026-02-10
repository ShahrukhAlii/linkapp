plugins {
    id("com.android.application")
    id("kotlin-android")
    id("com.google.gms.google-services") // Firebase Google Services plugin
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.linkap"
    compileSdk = 34
    ndkVersion = "25.2.9519653"

    defaultConfig {
        applicationId = "com.example.linkap"
        minSdk = 21
        targetSdk = 34
        versionCode = 1
        versionName = "1.0.0"
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = "17"
    }

    buildTypes {
        release {
            // For now use debug signing, replace with release config in production
            signingConfig = signingConfigs.getByName("debug")
        }
    }

    buildFeatures {
        viewBinding = true
    }
}

// ✅ Dependencies must be outside android { } block
dependencies {
    // Firebase core and auth
    implementation("com.google.firebase:firebase-core:21.2.0")
    implementation("com.google.firebase:firebase-auth:22.1.1")

    // Google Sign-In
    implementation("com.google.android.gms:play-services-auth:20.6.0")

    // Flutter embedding (needed for Flutter apps)
    implementation("io.flutter:flutter_embedding_debug:1.0.0")
}

// ✅ Apply Google Services plugin at the bottom
apply(plugin = "com.google.gms.google-services")
