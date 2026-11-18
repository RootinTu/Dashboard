import java.util.Base64

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Flutter's Dart define must also gate native startup. A Dart-only guard runs
// after Activity creation and plugin registration, too late to isolate SDKs.
val decodedDartDefines = (project.findProperty("dart-defines") as? String)
    .orEmpty()
    .split(',')
    .filter { it.isNotBlank() }
    .mapNotNull { encoded ->
        runCatching { String(Base64.getDecoder().decode(encoded), Charsets.UTF_8) }.getOrNull()
    }
val referencePreviewBuild = decodedDartDefines.contains("REFERENCE_PREVIEW=true")
val compatibilityRendererBuild = referencePreviewBuild ||
    decodedDartDefines.contains("COMPAT_RENDERER=true")

android {
    namespace = "com.apexride.apex_dash"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    buildFeatures {
        buildConfig = true
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.apexride.apex_dash"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        buildConfigField("boolean", "REFERENCE_PREVIEW", referencePreviewBuild.toString())
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

// Derive the preview manifest from the normal one to avoid maintaining two
// copies. A normal build keeps Flutter's default renderer selection unchanged.
if (compatibilityRendererBuild) {
    val baseManifest = layout.projectDirectory.file("src/main/AndroidManifest.xml")
    val previewManifest = layout.buildDirectory.file("generated/preview/AndroidManifest.xml")
    val generatePreviewManifest = tasks.register("generatePreviewAndroidManifest") {
        inputs.file(baseManifest)
        outputs.file(previewManifest)
        doLast {
            val output = previewManifest.get().asFile
            output.parentFile.mkdirs()
            output.writeText(baseManifest.asFile.readText().replace(
                "</application>",
                """<meta-data android:name="io.flutter.embedding.android.EnableImpeller" android:value="false" />
    </application>"""
            ))
        }
    }
    android.sourceSets.getByName("main").manifest.srcFile(previewManifest)
    tasks.matching {
        it.name != "generatePreviewAndroidManifest" &&
            (it.name == "preBuild" || it.name.contains("Manifest") || it.name.startsWith("extractDeepLinks"))
    }.configureEach { dependsOn(generatePreviewManifest) }
}

flutter {
    source = "../.."
}

dependencies {
    implementation("com.tencent.map.geolocation:TencentLocationSdk-openplatform:7.6.1.4")
}
