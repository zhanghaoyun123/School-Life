plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.schoollife.app"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.schoollife.app"
        minSdk = flutter.minSdkVersion              // Android 5.0
        targetSdk = 36           // Android 15
        versionCode = 1
        versionName = "1.0.0"
        ndk {
            // 支持所有常见 CPU 架构，适配绝大多数实体手机
            abiFilters += listOf("armeabi-v7a", "arm64-v8a", "x86_64")
        }
    }

    buildTypes {
        release {
            // Debug 签名先使用，正式发布时再替换
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    // AppCompat（BarcodeScanActivity 继承 AppCompatActivity）
    implementation("androidx.appcompat:appcompat:1.6.1")

    // CameraX 相机预览 + 图像分析
    implementation("androidx.camera:camera-core:1.3.4")
    implementation("androidx.camera:camera-camera2:1.3.4")
    implementation("androidx.camera:camera-lifecycle:1.3.4")
    implementation("androidx.camera:camera-view:1.3.4")

    // ML Kit Barcode Scanning（条形码/二维码识别）
    implementation("com.google.mlkit:barcode-scanning:17.2.0")

    // ML Kit Text Recognition（OCR 文字识别）
    implementation("com.google.mlkit:text-recognition:16.0.0")
    // ML Kit Text Recognition 中文模型（仅在需要时按需加载）
    implementation("com.google.mlkit:text-recognition-chinese:16.0.1")
}
