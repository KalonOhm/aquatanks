import org.jetbrains.kotlin.gradle.dsl.JvmTarget

plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
}

// The Rails server the app shows. 10.0.2.2 is how the emulator reaches this PC.
// Use another with: gradlew installDebug -PbaseUrl=http://192.168.1.20:3000
val baseUrl = providers.gradleProperty("baseUrl").getOrElse("http://10.0.2.2:3000")

android {
    namespace = "com.aquatanks.app"
    compileSdk = 36

    defaultConfig {
        // Permanent once the app is on Google Play
        applicationId = "com.aquatanks.app"
        minSdk = 28
        targetSdk = 36
        versionCode = 1
        versionName = "0.1"
        buildConfigField("String", "BASE_URL", "\"$baseUrl\"")
    }

    buildFeatures {
        buildConfig = true
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
}

kotlin {
    compilerOptions {
        jvmTarget.set(JvmTarget.JVM_17)
    }
}

dependencies {
    implementation("dev.hotwire:core:1.3.1")
    implementation("dev.hotwire:navigation-fragments:1.3.1")
    implementation("com.google.android.material:material:1.12.0")
    implementation("androidx.constraintlayout:constraintlayout:2.2.1")
}
