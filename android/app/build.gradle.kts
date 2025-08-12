plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.my_app"
    compileSdk = 35
    ndkVersion = "27.0.12077973"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "com.example.my_app"
        minSdk = 21 
        targetSdk = 35
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // Uncomment this if you already created a release keystore
    /*
    signingConfigs {
        create("release") {
            storeFile = file("key.jks") // Make sure this file exists
            storePassword = "your-store-password"
            keyAlias = "your-key-alias"
            keyPassword = "your-key-password"
        }
    }
    */

    buildTypes {
        release {
             signingConfig = signingConfigs.getByName("debug") 
            // Remove signing config to build unsigned APK (local debug only)
            // signingConfig = signingConfigs.getByName("release") // Uncomment if using real keystore

            // Good for now to avoid proguard errors
            isMinifyEnabled = false
            isShrinkResources = false
        }
    }
}

flutter {
    source = "../.."
}
