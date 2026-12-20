import java.io.FileInputStream
import java.util.Properties

// "VesperTV Sports helper" add-on (2026-12-03): Sports Trak's scores come from ESPN, which refuses
// most VPN servers (Reddit vpnify, Discord NordVPN). VPN apps split traffic per app, so this tiny app
// fetches only the score sites for VesperTV and the viewer leaves it out of the VPN; VesperTV and its
// streams stay in. It answers only apps signed with VesperTV's key (signature permission + a caller
// check in FetchProvider) and only for the hosts in FetchProvider.ALLOWED: never an open proxy.
// Build: from android/, `./gradlew :sportshelper:assembleRelease` (after `flutter build apk --config-only`).
plugins {
    id("com.android.application")
}

val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties()
val hasReleaseKeystore = keystorePropertiesFile.exists()
if (hasReleaseKeystore) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "com.nox.nox_iptv.sportshelper"
    compileSdk = 36

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.nox.nox_iptv.sportshelper"
        minSdk = 24
        targetSdk = 36
        // Bump on any change (VesperTV reads it: SportsHelper.status).
        versionCode = 2
        versionName = "2.0"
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

    buildTypes {
        release {
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"))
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
    // HelperRulesTest (`./gradlew :sportshelper:testDebugUnitTest`).
    testImplementation("junit:junit:4.13.2")
}
