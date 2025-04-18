import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:kakao_flutter_sdk_user/kakao_flutter_sdk_user.dart';
import 'package:weclimb_revive/presentation/pages/onboarding_page/login_page/login_page.dart';
import 'package:weclimb_revive/presentation/pages/onboarding_page/privacy_policy_page/privacy_policy_page.dart';
import 'package:weclimb_revive/presentation/pages/onboarding_page/user_info_input_page/user_info_input_page.dart';
import 'firebase_options.dart';
import 'package:weclimb_revive/core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:camera/camera.dart';
import 'package:weclimb_revive/presentation/pages/home_page/home_page.dart';
import 'package:weclimb_revive/presentation/pages/gym_search_page/gym_search_page.dart';
import 'package:weclimb_revive/presentation/pages/user_page/user_page.dart';
import 'package:weclimb_revive/core/dicontainer/dicontainer.dart';
import 'package:weclimb_revive/presentation/pages/camera_page/camera_screen.dart';
import 'package:weclimb_revive/presentation/pages/gym_detail_page/gym_detail_page.dart';
import 'package:weclimb_revive/presentation/pages/onboarding_page/signup_complete_page/signup_complete_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:weclimb_revive/presentation/pages/profile_page/profile_setting.dart';
import 'package:weclimb_revive/presentation/pages/setting_page/preferences_page.dart';

List<CameraDescription>? cameras;
// 전역 Navigator 키 추가
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables
  await dotenv.load();

  // Firebase 초기화
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Kakao SDK 초기화
  final kakaoNativeAppKey = dotenv.env['KAKAO_NATIVE_APP_KEY'];
  if (kakaoNativeAppKey == null) {
    throw Exception('Kakao native app key is not set');
  }
  KakaoSdk.init(nativeAppKey: kakaoNativeAppKey);

  // ProviderContainer 생성
  final container = ProviderContainer();

  // 사용 가능한 카메라 가져오기
  cameras =
      await container
          .read(cameraInitializerUsecaseProvider)
          .initializeCameras();

  final initialRoute =
      FirebaseAuth.instance.currentUser == null ? '/' : '/homepage';

  runApp(
    ProviderScope(child: MyApp(cameras: cameras!, initialRoute: initialRoute)),
  );
}

class MyApp extends StatelessWidget {
  final List<CameraDescription> cameras;
  final String initialRoute;

  const MyApp({super.key, this.cameras = const [], required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'title',
      navigatorKey: navigatorKey,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.transparent,
        splashColor: Colors.transparent,
        scaffoldBackgroundColor: AppColors.systemBackground,
        appBarTheme: AppBarTheme(
          scrolledUnderElevation: 0,
          backgroundColor: AppColors.systemBackground,
          elevation: 0,
          foregroundColor: Colors.black,
        ),
      ),
      initialRoute: initialRoute,
      routes: {
        '/': (context) => const LoginPage(),
        '/homepage': (context) => const HomePage(),
        '/search':
            (context) => const GymSearchPage(searchType: GymSearchType.search),
        '/user': (context) => const UserPage(),
        '/camera': (context) => const CameraPage(),
        '/gym_record':
            (context) => const GymSearchPage(searchType: GymSearchType.record),
        '/userinfoinput': (context) => const UserInfoInputPage(),
        '/privacypolicy': (context) => PrivacyPolicyPage(),
        '/gym_favourite':
            (context) =>
                const GymSearchPage(searchType: GymSearchType.favourite),
        '/gym_home':
            (context) => const GymSearchPage(searchType: GymSearchType.homeGym),
        '/gym_detail': (context) => const GymDetailPage(),
        '/signupcompletepage': (context) => SignupCompletePage(),
        '/profilesettingpage': (context) => ProfileSettingPage(),
        '/preferences': (context) => const PreferencesPage(),
      },
    );
  }
}
