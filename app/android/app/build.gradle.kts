import java.util.Base64
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release imzası: android/key.properties (git-də yoxdur). APK yeniləməsi yalnız EYNİ açarla
// imzalanmış build-lər arasında işləyir — açarı itirmək = bütün istifadəçilər app-ı silib yenidən
// quraşdırmalıdır. Açarın ehtiyat nüsxəsini saxla.
val keystoreProperties = Properties().apply {
    val f = rootProject.file("key.properties")
    if (f.exists()) f.inputStream().use { load(it) }
}
val hasReleaseKey = keystoreProperties.getProperty("storeFile") != null

// Release build backend ünvanı olmadan getməsin (2026-12-09). Android Studio-nun «Generate Signed
// APK»-ı --dart-define ötürmür: APK quraşdırılır, amma UPDATE_API_URL boş olduğu üçün app hesabı
// (qeydiyyat, sinif) və yeniləməni səssizcə gizlədir. Buraxılış: tool/release_android.sh.
// Bilərəkdən backend-siz yerli sınaq: flutter build apk --android-project-arg=lisany.noBackend=true
val dartDefines: List<String> =
    (project.findProperty("dart-defines") as String?)
        ?.split(",")
        ?.filter { it.isNotBlank() }
        ?.map { String(Base64.getDecoder().decode(it)) }
        ?: emptyList()
val hasBackend = dartDefines.any { it.startsWith("UPDATE_API_URL=") && it.length > "UPDATE_API_URL=".length }
// Google Play variantı: APK yeniləməsi və məhdud icazələr çıxarılır (src/play/AndroidManifest.xml).
val isPlay = "LISANY_CHANNEL=play" in dartDefines
gradle.taskGraph.whenReady {
    // AAB yalnız Play üçündür — APK kanalının manifesti (REQUEST_INSTALL_PACKAGES) ora düşməsin.
    if (!isPlay && allTasks.any { it.project == project && it.name == "bundleRelease" }) {
        throw GradleException("✗ AAB Play kanalı olmadan qurulmur. Əvəzinə:  zsh app/tool/release_play.sh")
    }
    val release = allTasks.any { it.project == project && Regex("(assemble|bundle|package)Release").matches(it.name) }
    if (release && !hasBackend && project.findProperty("lisany.noBackend") != "true") {
        throw GradleException(
            "✗ Release build-də UPDATE_API_URL yoxdur — app hesab/qeydiyyatı göstərməyəcək.\n" +
                "  Android Studio-nun «Generate Signed APK»-ını işlətmə, əvəzinə:  zsh app/tool/release_android.sh\n" +
                "  (bilərəkdən backend-siz: --android-project-arg=lisany.noBackend=true)",
        )
    }
}

android {
    namespace = "com.cafarovceyxun.lisany"
    compileSdk = 37 // flutter_local_notifications 23 + androidx.core 1.19 tələb edir (2026-12-08)
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // flutter_local_notifications (gündəlik xatırlatma) java.time-ı köhnə Android-də də işlədir.
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.cafarovceyxun.lisany"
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

    // `--target-platform android-arm64` yalnız Flutter-in öz .so-larını süzür; plugin-lər (dartjni, datastore)
    // armeabi-v7a/x86_64 fayllarını yenə qoyur və APK 32-bit telefona quraşdırılıb açılmazdı (libflutter yoxdur).
    // `ndk.abiFilters` işləmir — Flutter plugin-i onu silib öz siyahısını yazır. Ona görə qablaşdırmada çıxarırıq (2026-12-11).
    val abiOf = mapOf("android-arm64" to "arm64-v8a", "android-arm" to "armeabi-v7a", "android-x64" to "x86_64")
    val onlyAbi = abiOf[project.findProperty("target-platform")?.toString()]
    if (onlyAbi != null) {
        packaging {
            jniLibs {
                excludes += (abiOf.values + "x86" - onlyAbi).map { "lib/$it/**" }
            }
        }
    }

    if (isPlay) {
        sourceSets.getByName("release").manifest.srcFile("src/play/AndroidManifest.xml")
    }

    signingConfigs {
        if (hasReleaseKey) {
            create("release") {
                storeFile = file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            // key.properties yoxdursa debug açarı — yalnız yerli sınaq üçün. Buraxılış skripti
            // (tool/release_android.sh) debug imzalı APK-nı buraxmağa icazə vermir.
            signingConfig = if (hasReleaseKey) {
                signingConfigs.getByName("release")
            } else {
                logger.warn("⚠️ android/key.properties yoxdur — release build DEBUG açarı ilə imzalanır")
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

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
