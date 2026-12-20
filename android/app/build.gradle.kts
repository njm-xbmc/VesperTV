import java.net.URI
import java.nio.file.Files
import java.nio.file.StandardCopyOption
import java.security.MessageDigest

import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Real release signing key — see android/key.properties (gitignored,
// never committed) for the actual secrets. Falls back to the debug
// keystore when that file is missing (e.g. a fresh clone without it)
// so `flutter run`/local builds without the real key still work; only
// an intentional release build meant for distribution needs it present.
val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties()
val hasReleaseKeystore = keystorePropertiesFile.exists()
if (hasReleaseKeystore) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

// Alpha builds (owner, 2026-12-04: "installed beside any existing VesperTV app so my alpha testers can start
// fresh"): their own app id (own data), name, icon, TV banner and link scheme, so the regular app is never touched.
//   flutter build apk --release --android-project-arg=vesperAlpha=true --dart-define=VESPER_ALPHA=true
// Without the switch nothing changes.
val vesperAlpha = (project.findProperty("vesperAlpha") as String?) == "true"

android {
    namespace = "com.nox.nox_iptv"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    // resValue below (the launcher search's authority): off by default since AGP 8.
    buildFeatures {
        resValues = true
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        // B2B build: its own package, installs alongside VesperTV
        applicationId = if (vesperAlpha) "b2b.vesper.tv.alpha" else "b2b.vesper.tv"
        manifestPlaceholders += mapOf(
            "appLabel" to (if (vesperAlpha) "B2B VESPER TV Alpha" else "B2B VESPER TV"),
            "appIcon" to (if (vesperAlpha) "@mipmap/vespertv_alpha_launcher" else "@mipmap/vespertv_launcher"),
            "appBanner" to (if (vesperAlpha) "@drawable/vespertv_alpha_banner" else "@drawable/vespertv_banner"),
            // Launcher cards and the sync page open the app through this scheme: the alpha's own, or a
            // stable app's cards would ask which app opens them.
            "linkScheme" to (if (vesperAlpha) "vespertv-alpha" else "vespertv"),
            // The phone-camera sync link stays the regular app's (verified for it only).
            // B2B: the owner's own relay (b2b-android.yml sets VESPER_PAIR_HOST)
            "pairHost" to (System.getenv("VESPER_PAIR_HOST")?.takeIf { it.isNotBlank() }
                ?: if (vesperAlpha) "alpha.pair.vespertv.app" else "pair.vespertv.app"),
        )
        // The TV launcher's search (res/xml/searchable.xml, LauncherSearchProvider.kt): an XML
        // resource can't read manifest placeholders, so the provider's authority comes from here.
        resValue("string", "vesper_search_authority", "$applicationId.search")
        resValue("string", "vesper_search_label", if (vesperAlpha) "B2B VESPER TV Alpha" else "B2B VESPER TV")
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
        if (hasReleaseKeystore) {
            create("release") {
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
            }
        }
    }

    // Usenet engine (UsenetEngine.kt): the executable from the fetchUsenetEngine task below, and its
    // license notices (assets/usenet-licenses). Extracted on install: it is started, not loaded.
    sourceSets {
        getByName("main") {
            jniLibs.srcDir(layout.buildDirectory.dir("generated/usenet/jniLibs").get().asFile)
            // WireGuard engine (WireGuardEngine.kt): built by buildWireGuardEngine below, and the
            // licenses of what it links (assets/wireguard-licenses).
            jniLibs.srcDir(layout.buildDirectory.dir("generated/wireguard/jniLibs").get().asFile)
            assets.srcDir(rootProject.file("wireguard/assets"))
            assets.srcDir(rootProject.file("usenet/assets"))
        }
    }
    packaging {
        jniLibs {
            useLegacyPackaging = true
            keepDebugSymbols += "**/libnuvio_usenet.so"
            keepDebugSymbols += "**/libvesper_wg.so"
        }
    }

    buildTypes {
        debug {
            // A distinct package id (+ label override in
            // src/debug/AndroidManifest.xml) so this installs side-by-side
            // with the real release build instead of replacing it — lets a
            // debug build (real Dart stack traces, none of release's
            // stripped assertions) be used to chase a hard-to-diagnose
            // crash on a real device without disturbing the stable app or
            // its data.
            applicationIdSuffix = ".debug"
        }
        release {
            // Real key when key.properties is present (see above); falls
            // back to the debug keystore otherwise so this still builds
            // on a machine that hasn't set one up. Confirmed as a real
            // issue before this: every prior release was debug-signed,
            // which uses the same well-known shared password on every
            // dev machine — no real guarantee a downloaded APK actually
            // came from this project, and some scanners specifically
            // flag a debug-signed release build as suspicious.
            signingConfig = if (hasReleaseKeystore) {
                signingConfigs.getByName("release")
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

dependencies {
    implementation("androidx.work:work-runtime:2.10.5")
    // Watch Next + the Favourites row on Android TV launchers (LauncherChannels.kt).
    implementation("androidx.tvprovider:tvprovider:1.1.0")
    // Network folder (SMB) for recordings and downloads (NetworkFolder.kt).
    implementation("com.hierynomus:smbj:0.14.0")
    // V-Musik's player + media session (MusicService.kt): the same media3 the vendored video
    // player uses (third_party/video_player_android: 1.9.2), so one copy goes in the APK.
    implementation("androidx.media3:media3-exoplayer:1.9.2")
    implementation("androidx.media3:media3-exoplayer-hls:1.9.2")
    implementation("androidx.media3:media3-session:1.9.2")
    testImplementation("junit:junit:4.13.2")
    // Real org.json on the JVM for UsenetEngineTest (android.jar's is a stub there).
    testImplementation("org.json:json:20240303")
}

flutter {
    source = "../.."
}

// The Nuvio usenet engine (android/usenet/README.md): the pinned Android executables, downloaded once
// into android/usenet/prebuilt (git-ignored), checked against manifest.json's SHA-256 and copied to
// build/generated/usenet/jniLibs/<abi>/libnuvio_usenet.so for the APK. ARM only (boxes and phones).
fun usenetSha256(file: File): String {
    val digest = MessageDigest.getInstance("SHA-256")
    file.inputStream().use { input ->
        val buffer = ByteArray(65536)
        while (true) {
            val count = input.read(buffer)
            if (count < 0) break
            digest.update(buffer, 0, count)
        }
    }
    return digest.digest().joinToString("") { "%02x".format(it) }
}

val usenetRoot = rootProject.file("usenet")
val usenetGenerated = layout.buildDirectory.dir("generated/usenet/jniLibs")
val fetchUsenetEngine = tasks.register("fetchUsenetEngine") {
    val manifestFile = File(usenetRoot, "manifest.json")
    inputs.file(manifestFile)
    outputs.dir(usenetGenerated)
    doLast {
        val manifest = groovy.json.JsonSlurper().parse(manifestFile) as Map<*, *>
        val sums = manifest["binarySha256"] as Map<*, *>
        val baseUrl = manifest["downloadBaseUrl"] as String
        check(baseUrl.matches(Regex("https://github\\.com/[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+/releases/download/[A-Za-z0-9_.-]+"))) {
            "Invalid usenet engine release URL"
        }
        for (abi in listOf("arm64-v8a", "armeabi-v7a")) {
            val expected = sums[abi] as String
            check(expected.matches(Regex("[0-9a-f]{64}"))) { "Invalid usenet engine checksum for $abi" }
            val prebuilt = File(usenetRoot, "prebuilt/$abi/libnuvio_usenet.so")
            if (!prebuilt.exists() || usenetSha256(prebuilt) != expected) {
                check(!gradle.startParameter.isOffline) { "Usenet engine for $abi is missing: build once online" }
                prebuilt.parentFile.mkdirs()
                val part = File(prebuilt.parentFile, "libnuvio_usenet.so.part")
                logger.lifecycle("Downloading the usenet engine for $abi")
                val connection = URI("$baseUrl/libnuvio_usenet-$abi.so").toURL().openConnection()
                connection.connectTimeout = 30000
                connection.readTimeout = 120000
                connection.getInputStream().use { input -> part.outputStream().use { input.copyTo(it) } }
                check(usenetSha256(part) == expected) {
                    part.delete()
                    "Usenet engine download for $abi failed its SHA-256 check"
                }
                Files.move(part.toPath(), prebuilt.toPath(),
                    StandardCopyOption.REPLACE_EXISTING)
            }
            val out = usenetGenerated.get().file("$abi/libnuvio_usenet.so").asFile
            out.parentFile.mkdirs()
            prebuilt.copyTo(out, overwrite = true)
        }
    }
}
tasks.named("preBuild") { dependsOn(fetchUsenetEngine) }

// VesperTV's WireGuard engine (android/wireguard/README.md, WireGuardEngine.kt): built from its Go
// source into build/generated/wireguard/jniLibs/<abi>/libvesper_wg.so (an executable named lib*.so so
// the installer extracts it). Go: local.properties `go.dir`, GOROOT, C:/src/go or PATH; armv7 and
// x86_64 link with the NDK's clang (Go's Android ports need it), arm64 doesn't. No Go here = no
// engine in the APK, and Settings says WireGuard isn't in this build. -PwireguardAbis=arm64-v8a,...
// picks the ABIs (default all three).
fun wireguardGo(): String? {
    val exe = if (System.getProperty("os.name").lowercase().contains("windows")) "go.exe" else "go"
    val local = Properties().also { props ->
        val f = rootProject.file("local.properties")
        if (f.exists()) FileInputStream(f).use { props.load(it) }
    }
    val roots = listOfNotNull(local.getProperty("go.dir"), System.getenv("GOROOT"), "C:/src/go")
    for (root in roots) {
        val go = File(root, "bin/$exe")
        if (go.canExecute()) return go.absolutePath
    }
    for (dir in (System.getenv("PATH") ?: "").split(File.pathSeparator)) {
        val go = File(dir, exe)
        if (go.canExecute()) return go.absolutePath
    }
    return null
}

val wireguardRoot = rootProject.file("wireguard")
val wireguardGenerated = layout.buildDirectory.dir("generated/wireguard/jniLibs")
val wireguardAbis = ((project.findProperty("wireguardAbis") as String?) ?: "arm64-v8a,armeabi-v7a,x86_64")
    .split(",").map { it.trim() }.filter { it.isNotEmpty() }
val wireguardNdk = File(android.sdkDirectory, "ndk/${android.ndkVersion}")
val buildWireGuardEngine = tasks.register("buildWireGuardEngine") {
    inputs.files(fileTree(wireguardRoot) {
        include("*.go", "go.mod", "go.sum")
        exclude("*_test.go")
    })
    inputs.property("abis", wireguardAbis.joinToString(","))
    outputs.dir(wireguardGenerated)
    doLast {
        val go = wireguardGo()
        if (go == null) {
            logger.warn("WireGuard engine not built: no Go toolchain (local.properties go.dir)")
            return@doLast
        }
        val windows = System.getProperty("os.name").lowercase().contains("windows")
        val host = when {
            windows -> "windows-x86_64"
            System.getProperty("os.name").lowercase().contains("mac") -> "darwin-x86_64"
            else -> "linux-x86_64"
        }
        val clang = File(wireguardNdk, "toolchains/llvm/prebuilt/$host/bin")
        val suffix = if (windows) ".cmd" else ""
        // ABI -> GOARCH and the NDK compiler (null: pure Go links on its own).
        val targets = mapOf(
            "arm64-v8a" to Pair("arm64", null),
            "armeabi-v7a" to Pair("arm", "armv7a-linux-androideabi21-clang$suffix"),
            "x86_64" to Pair("amd64", "x86_64-linux-android21-clang$suffix"),
        )
        for (abi in wireguardAbis) {
            val (arch, cc) = targets[abi] ?: error("Unknown WireGuard ABI $abi")
            val out = wireguardGenerated.get().file("$abi/libvesper_wg.so").asFile
            out.parentFile.mkdirs()
            val builder = ProcessBuilder(go, "build", "-trimpath", "-buildvcs=false",
                "-ldflags=-s -w -buildid=", "-o", out.absolutePath, ".")
                .directory(wireguardRoot)
                .redirectErrorStream(true)
            val env = builder.environment()
            env["GOOS"] = "android"
            env["GOARCH"] = arch
            env["GOARM"] = "7"
            env["GOFLAGS"] = "-mod=readonly"
            if (cc != null) {
                env["CGO_ENABLED"] = "1"
                env["CC"] = File(clang, cc).absolutePath
            } else {
                env["CGO_ENABLED"] = "0"
            }
            logger.lifecycle("Building the WireGuard engine for $abi")
            val process = builder.start()
            val output = process.inputStream.bufferedReader().readText()
            check(process.waitFor() == 0) { "WireGuard engine build for $abi failed: $output" }
        }
    }
}
tasks.named("preBuild") { dependsOn(buildWireGuardEngine) }
