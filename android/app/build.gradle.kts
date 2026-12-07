import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Firma para Google Play: el AAB (bundleRelease) va con la clave de subida de key.properties
// (fuera de git). El APK de GitHub sigue con la clave de debug, para que se actualice encima.
val clavePlay = Properties().apply {
    val archivo = rootProject.file("key.properties")
    if (archivo.exists()) archivo.inputStream().use { load(it) }
}
val esParaPlay = gradle.startParameter.taskNames.any { it.contains("bundle", ignoreCase = true) }

android {
    namespace = "com.coloresdegramonia.colores_de_gramonia"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.coloresdegramonia.app"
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
        if (clavePlay.isNotEmpty()) {
            create("play") {
                storeFile = file(clavePlay.getProperty("storeFile"))
                storePassword = clavePlay.getProperty("storePassword")
                keyAlias = clavePlay.getProperty("keyAlias")
                keyPassword = clavePlay.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (esParaPlay) {
                if (clavePlay.isEmpty()) {
                    throw GradleException("Falta android/key.properties: el AAB de Play no se firma con debug.")
                }
                signingConfigs.getByName("play")
            } else {
                signingConfigs.getByName("debug")
            }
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
