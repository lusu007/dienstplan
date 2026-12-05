import java.util.Properties

plugins {
    id("com.android.application")
    id("com.google.devtools.ksp") version "2.3.15"
    id("dev.flutter.flutter-gradle-plugin")
    id("io.sentry.android.gradle")
}

val localProperties = Properties()
val localPropertiesFile = rootProject.file("local.properties")
if (localPropertiesFile.exists()) {
    localPropertiesFile.inputStream().use { inputStream ->
        localProperties.load(inputStream)
    }
}

val flutterVersionCode = localProperties.getProperty("flutter.versionCode") ?: "1"
val flutterVersionName = localProperties.getProperty("flutter.versionName") ?: "1.0"

android {
    namespace = "io.scelus.dienstplan"
    compileSdk = 37
    ndkVersion = "28.2.13676358"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_21
        targetCompatibility = JavaVersion.VERSION_21
        isCoreLibraryDesugaringEnabled = true
    }

    kotlin {
        jvmToolchain(25)
        compilerOptions {
            jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_21
        }
    }

    buildFeatures {
        resValues = true
    }

    defaultConfig {
        applicationId = "io.scelus.dienstplan"
        testInstrumentationRunner = "androidx.test.runner.AndroidJUnitRunner"
        // You can update the following values to match your application needs.
        // For more information, see: https://docs.flutter.dev/deployment/android#reviewing-the-gradle-build-configuration.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutterVersionCode.toInt()
        versionName = flutterVersionName
    }

    signingConfigs {
        create("release") {
            if (System.getenv()["ANDROID_KEYSTORE_BASE64"] != null) {
                storeFile = file("keystore.jks")
                storePassword = System.getenv()["ANDROID_KEYSTORE_PASSWORD"]
                keyAlias = System.getenv()["ANDROID_KEY_ALIAS"]
                keyPassword = System.getenv()["ANDROID_KEY_PASSWORD"]
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
            isMinifyEnabled = true
            isShrinkResources = true
        }
        debug {
            isDebuggable = true
        }
    }

    flavorDimensions += "default"
    productFlavors {
        create("dev") {
            dimension = "default"
            applicationIdSuffix = ".dev"
            resValue("string", "app_name", "Dienstplan Dev")
        }
        create("prod") {
            dimension = "default"
            applicationIdSuffix = ""
            resValue("string", "app_name", "Dienstplan")
        }
    }

    bundle {
        language {
            enableSplit = false
        }
        density {
            enableSplit = true
        }
        abi {
            enableSplit = true
        }
    }
}

flutter {
    source = "../.."
}

sentry {
    org.set("scelus-development")
    projectName.set("dienstplan")
    // Local and PR builds generate the mapping ID without uploading anything.
    autoUploadProguardMapping.set(System.getenv("SENTRY_UPLOAD") == "true")
    ignoredBuildTypes.set(setOf("debug", "profile"))
    ignoredFlavors.set(setOf("dev"))
    // The Flutter SDK supplies the native SDK and the Dart plugin uploads symbols.
    autoInstallation { enabled.set(false) }
    tracingInstrumentation { enabled.set(false) }
    includeDependenciesReport.set(false)
    telemetry.set(false)
}

dependencies {
    androidTestImplementation("androidx.test:runner:1.7.0")
    androidTestImplementation("androidx.test.ext:junit:1.3.0")
    implementation("androidx.appfunctions:appfunctions:1.0.0-rc01")
    ksp("androidx.appfunctions:appfunctions-compiler:1.0.0-rc01")
    implementation("org.jetbrains.kotlinx:kotlinx-coroutines-android:1.10.2")
    testImplementation("junit:junit:4.13.2")
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
}
