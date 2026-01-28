plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    // CAS Gradle Plugin - временно отключен, так как CAS SDK не зарегистрирован
    // id("com.cleveradssolutions.gradle-plugin") version "4.4.2"
}

android {
    namespace = "com.example.calc.calc"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.example.calc.calc"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }

}

dependencies {
    // Voice input intentionally removed.
    // Reasons:
    // - Huawei devices without GMS
    // - APK size constraints
    // - Runtime download not allowed
    // Decision: product does NOT support voice input.
}

flutter {
    source = "../.."
}

// CAS конфигурация - временно отключена, так как CAS SDK не зарегистрирован
// cas {
//     useAdvertisingId = true
//     includeOptimalAds = false  // Используем только Google AdMob
//     casId = "com.example.calc.calc"
// }
