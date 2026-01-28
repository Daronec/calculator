pluginManagement {
    val flutterSdkPath =
        run {
            val properties = java.util.Properties()
            file("local.properties").inputStream().use { properties.load(it) }
            val flutterSdkPath = properties.getProperty("flutter.sdk")
            require(flutterSdkPath != null) { "flutter.sdk not set in local.properties" }
            flutterSdkPath
        }

    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
        // Nimbus Artifactory только для специфичных SDK (не должен перехватывать Vosk)
        maven {
            url = uri("https://artifactory.adsbynimbus.com/artifactory/public")
            // Ограничиваем scope - только для Nimbus SDK
            content {
                includeGroupByRegex("com\\.nimbus.*")
                includeGroupByRegex("com\\.cleveradssolutions.*")
            }
        }
    }
}

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    id("com.android.application") version "8.9.1" apply false
    id("org.jetbrains.kotlin.android") version "2.1.0" apply false
}

include(":app")
