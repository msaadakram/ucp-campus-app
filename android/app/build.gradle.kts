import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Local signing credentials. This file is NOT committed; see
// android/key.properties.example. Environment variables can be used in CI.
val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties()
if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.inputStream().use { input ->
        keystoreProperties.load(input)
    }
}

fun signingValue(propertyName: String, envName: String): String {
    val value = keystoreProperties.getProperty(propertyName) ?: System.getenv(envName)
    require(!value.isNullOrBlank()) {
        "Release signing requires $propertyName in android/key.properties " +
            "or $envName in the environment."
    }
    return value
}

android {
    namespace = "com.example.ucp"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Play Store identity: com.ucpuniversity. (The old
        // "com.example.ucp" package is what blocked installs, and
        // com.example.* is invalid for Play anyway.) The namespace stays
        // com.example.ucp — it is only the code package for
        // MainActivity and does not need to match the application id.
        applicationId = "com.ucpuniversity"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        // Stable release key (30-year validity). Never silently fall back
        // to the debug key; a machine without the keystore or credentials
        // must fail loudly instead of producing an unusable Play upload.
        create("release") {
            val keystorePath = keystoreProperties.getProperty("storeFile")
                ?: System.getenv("UCP_RELEASE_KEYSTORE")
                ?: "/home/ubuntu/ucp-release.keystore"
            val ks = File(keystorePath)
            require(ks.exists()) {
                "Release signing requires $keystorePath, which is missing. " +
                    "Restore the keystore (a copy lives in " +
                    "/home/ubuntu/ucp-signing-backup/) or build a debug APK."
            }
            storeFile = ks
            storePassword = signingValue("storePassword", "UCP_RELEASE_STORE_PASSWORD")
            keyAlias = signingValue("keyAlias", "UCP_RELEASE_KEY_ALIAS")
            keyPassword = signingValue("keyPassword", "UCP_RELEASE_KEY_PASSWORD")
            storeType = keystoreProperties.getProperty("storeType")
                ?: System.getenv("UCP_RELEASE_STORE_TYPE")
                ?: "PKCS12"
            // minSdk is 24, so v1 (JAR signing) is not needed for any device
            // we support. v2 covers Android 7.0+; v3 adds proof-of-rotation,
            // so this upload key can later be rotated in place instead of
            // bricking sideloaded installs.
            enableV1Signing = false
            enableV2Signing = true
            enableV3Signing = true
            enableV4Signing = false
        }
    }

    buildTypes {
        release {
            // No debug-key fallback: a missing keystore is an error, not a
            // release build signed with the wrong certificate.
            signingConfig = signingConfigs.getByName("release")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
