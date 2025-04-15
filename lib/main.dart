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
<<<<<<< HEAD
import 'package:weclimb_revive/presentation/pages/user_sum_gym_page/user_sum_gym_page.dart';
import 'package:weclimb_revive/presentation/pages/daily_record_page/daily_record_page.dart';
import 'package:weclimb_revive/presentation/pages/gym_detail_page/gym_detail_page.dart';
=======
import 'package:weclimb_revive/presentation/pages/onboarding_page/signup_complete_page/signup_complete_page.dart';
>>>>>>> 3393b95 (컴플릭잡기)
import 'package:firebase_auth/firebase_auth.dart';

List<CameraDescription>? cameras;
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
      FirebaseAuth.instance.currentUser == null ? '/' : '/';

  runApp(ProviderScope(child: MyApp(cameras: cameras!, initialRoute: initialRoute)));
}

class MyApp extends StatelessWidget {
  final List<CameraDescription> cameras;
  final String initialRoute;

  const MyApp({super.key, this.cameras = const [], required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'title',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.transparent,
        splashColor: Colors.transparent,
        scaffoldBackgroundColor: AppColors.systemBackground,
        appBarTheme: AppBarTheme(
          backgroundColor: AppColors.systemBackground,
          foregroundColor: Colors.black,
        ),
      ),
      initialRoute: initialRoute,
      routes: {
        '/': (context) => const LoginPage(),
        '/homepage': (context) => const HomePage(),
<<<<<<< HEAD
        '/search': (context) => const GymSearchPage(searchType: GymSearchType.search),
=======
        '/search': (context) => const GymSearchPage(searchType: GymSearchType.home),
>>>>>>> 3393b95 (컴플릭잡기)
        '/user': (context) => const UserPage(),
        '/camera': (context) => const CameraPage(),
        '/userinfoinput': (context) => const UserInfoInputPage(),
        '/privacypolicy': (context) => PrivacyPolicyPage(),
<<<<<<< HEAD
        // '/signupcompletepage': (context) => SignupCompletePage()
        '/gym_favourite': (context) => const GymSearchPage(searchType: GymSearchType.favourite),
        '/gym_home': (context) => const GymSearchPage(searchType: GymSearchType.homeGym),
        '/gym_detail': (context) => const GymDetailPage(),
=======
        '/signupcompletepage': (context) => SignupCompletePage()
>>>>>>> 3393b95 (컴플릭잡기)
      },
    );
  }
}
