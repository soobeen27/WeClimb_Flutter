plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    id("com.google.firebase.crashlytics")
    // END: FlutterFire Configuration
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.weclimbrevive"
    compileSdk = 35
    ndkVersion = "29.0.13113456"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.example.weclimbrevive"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 24
        targetSdk = 35
        versionCode = 1
        versionName = "1.0.0"

        // 네이티브 빌드 설정 추가
        externalNativeBuild {
            cmake {
                cppFlags += ""
            }
        }
    }

    // CMake 설정 파일 지정
    externalNativeBuild {
        cmake {
            path = file("CMakeLists.txt")
        }
        manifestPlaceholders = [kakaoScheme: "kakao3c576737292e95cb51b68fa1fa19c267"]
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
            
            // 로그 억제를 위한 ProGuard 설정 추가
            isMinifyEnabled = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
        
        debug {
            // 디버그 모드에서도 로그 억제 적용
            isMinifyEnabled = true // R8 활성화 상태 유지
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"), 
                "proguard-rules.pro"
            )
        }
    }

    // 라이브러리 중복 포함 오류 방지 (필요시)
    packagingOptions {
         pickFirsts += listOf("lib/armeabi-v7a/libffmpeg_bridge.so", 
                              "lib/arm64-v8a/libffmpeg_bridge.so",
                              "lib/x86/libffmpeg_bridge.so", 
                              "lib/x86_64/libffmpeg_bridge.so")
    }
}

flutter {
    source = "../.."
}

dependencies {
    //implementation(files("libs/ffmpeg-kit.aar"))
    //implementation(files("libs/smartexception-java-0.2.1.jar"))
    //implementation(files("libs/smartexception-common-0.2.1.jar"))
    // 다른 필요한 의존성이 있다면 여기에 추가
    implementation(fileTree(mapOf("dir" to "libs", "include" to listOf("*.jar", "*.aar"))))
}
