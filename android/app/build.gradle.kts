import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Firma de release: los datos de la clave viven en android/key.properties,
// que NO se sube a GitHub (.gitignore). La clave (.jks) se guarda fuera del
// repositorio. Se crea con tool/crear_firma.ps1.
val propiedadesFirma = Properties()
val archivoFirma = rootProject.file("key.properties")
if (archivoFirma.exists()) {
    propiedadesFirma.load(FileInputStream(archivoFirma))
}

android {
    namespace = "co.alexpino.claqueta"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Identificador definitivo de la app en Android.
        applicationId = "co.alexpino.claqueta"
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
        create("release") {
            if (archivoFirma.exists()) {
                keyAlias = propiedadesFirma["keyAlias"] as String
                keyPassword = propiedadesFirma["keyPassword"] as String
                storeFile = file(propiedadesFirma["storeFile"] as String)
                storePassword = propiedadesFirma["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            // Con key.properties se firma con la clave propia de release.
            // Sin él (por ejemplo, en otro PC) se usa la de depuración para que
            // el proyecto compile igual, y Gradle lo avisa.
            signingConfig = if (archivoFirma.exists()) {
                signingConfigs.getByName("release")
            } else {
                logger.warn("Sin android/key.properties: la APK release se firma con la clave de depuración.")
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
