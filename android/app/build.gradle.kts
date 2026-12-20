// ✅ CRITICAL: Required imports for signing configuration
import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// 🔔 Firebase (FCM): Plugin nur anwenden wenn google-services.json vorhanden ist.
// CI schreibt die Datei vor dem Build aus dem GOOGLE_SERVICES_JSON_BASE64 Secret.
// Lokal können Entwickler die Datei aus der Firebase Console kopieren.
val googleServicesFile = file("google-services.json")
if (googleServicesFile.exists()) {
    apply(plugin = "com.google.gms.google-services")
}

// 🔐 Release-Keystore laden (persistenter Key für APK-Over-the-Top-Updates).
// Quelle: android/key.properties → wird in CI aus GitHub-Secrets erzeugt.
// Ohne key.properties (lokale Dev-Umgebung) bleibt der Release-Build debug-signiert.
val keystorePropsFile = rootProject.file("key.properties")
val keystoreProps = Properties().apply {
    if (keystorePropsFile.exists()) {
        load(FileInputStream(keystorePropsFile))
    }
}
val hasReleaseKeystore = keystoreProps.getProperty("storeFile")?.isNotBlank() == true

android {
    namespace = "com.myapp.mobile"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
        isCoreLibraryDesugaringEnabled = true // ✅ FIX: Core library desugaring für flutter_local_notifications
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }
    
    // ✅ FIX: Disable Lint for faster builds
    lint {
        checkReleaseBuilds = false
        abortOnError = false
    }

    defaultConfig {
        applicationId = "com.myapp.mobile"
        // Android 8.0+ (API 26) – Pflicht für health: ^13.1.4 (Android Health Connect)
        minSdk = 26
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        // ARM64 (moderne Geräte) + ARM32 (ältere/32-bit Geräte)
        // x86_64 wird weggelassen – Shorebird unterstützt es nicht im Prod-Release
        ndk {
            abiFilters.addAll(listOf("arm64-v8a", "armeabi-v7a"))
            // Only for the emulator test in CI (-Pemulator=true).
            if (project.hasProperty("emulator")) abiFilters.add("x86_64")
        }
    }

    signingConfigs {
        // 🔐 Persistenter Release-Key (nur wenn key.properties vorhanden).
        // Damit sind alle zukünftigen APKs mit dem gleichen Key signiert →
        // User können Updates ohne Deinstallation installieren.
        if (hasReleaseKeystore) {
            create("release") {
                storeFile = rootProject.file(keystoreProps.getProperty("storeFile"))
                storePassword = keystoreProps.getProperty("storePassword")
                keyAlias = keystoreProps.getProperty("keyAlias")
                keyPassword = keystoreProps.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (hasReleaseKeystore) {
                signingConfigs.getByName("release")
            } else {
                // Fallback: Debug-Key (nur Dev / lokaler `flutter run --release`).
                // CI setzt IMMER key.properties aus den Secrets.
                signingConfigs.getByName("debug")
            }
            isMinifyEnabled = true // Enable code shrinking
            isShrinkResources = true // Enable resource shrinking
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
        }
    }
}

// tor-android (current security release) asks for compileSdk 37, which Flutter's
// Android plugin version cannot build against yet. The library is one Java class
// plus libtor.so and uses no API newer than ours; the emulator test
// (test_tor_window.yml) runs it for real. Remove this with compileSdk 37.
tasks.matching { it.name.startsWith("check") && it.name.endsWith("AarMetadata") }
    .configureEach { enabled = false }

// ✅ FIX: Core library desugaring dependency
dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")
    // NotificationCompat for the live call service (LiveCallService.kt).
    implementation("androidx.core:core-ktx:1.13.1")
    // Embedded Tor and its WebView proxy for checked onion pages (DoorActivity.kt).
    implementation("info.guardianproject:tor-android:0.4.9.18.1")
    implementation("androidx.webkit:webkit:1.12.1")
}

flutter {
    source = "../.."
}



