plugins {
    id("com.android.application")
    id("dev.flutter.flutter-gradle-plugin")
}

val keyPath = System.getenv("MYTUBE_KEYSTORE")

android {
    namespace = "com.mytube.app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.mytube.app"
        minSdk = maxOf(24, flutter.minSdkVersion)
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (!keyPath.isNullOrBlank()) {
            create("myTubeRelease") {
                storeFile = file(requireNotNull(keyPath))
                storePassword = requireNotNull(System.getenv("STORE_PASSWORD"))
                keyAlias = requireNotNull(System.getenv("KEY_ALIAS"))
                keyPassword = requireNotNull(System.getenv("KEY_PASSWORD"))
            }
        }
    }

    buildTypes {
        release {
            // A temporary key allows portfolio builds without production secrets.
            signingConfig = signingConfigs.getByName(
                if (keyPath.isNullOrBlank()) "debug" else "myTubeRelease"
            )
        }
    }
}

flutter {
    source = "../.."
}
