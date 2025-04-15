import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:kakao_flutter_sdk_user/kakao_flutter_sdk_user.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  Future<void> _handleGoogleSignIn() async {
    print('구글 로그인 버튼 클릭됨');
    final GoogleSignIn googleSignIn = GoogleSignIn(
      scopes: ['email', 'profile'],
    );
    try {
      final GoogleSignInAccount? account = await googleSignIn.signIn();
      if (account != null) {
        final GoogleSignInAuthentication auth = await account.authentication;
        final credential = GoogleAuthProvider.credential(
          accessToken: auth.accessToken,
          idToken: auth.idToken,
        );

        final userCredential = await FirebaseAuth.instance.signInWithCredential(
          credential,
        );
        print('Firebase 로그인 성공: ${userCredential.user?.displayName}');

        if (!mounted) return;
        Navigator.pushReplacementNamed(context, '/homepage');
      } else {
        print('구글 로그인 취소됨');
      }
    } catch (error, stack) {
      print('구글 로그인 오류: $error');
      print('스택 트레이스: $stack');
    }
  }

  Future<void> _handleKakaoLogin() async {
    try {
      print('카카오 로그인 버튼 클릭됨');
      bool isInstalled = await isKakaoTalkInstalled();
      print('카카오톡 설치 여부: $isInstalled');
      
      OAuthToken token = isInstalled
          ? await UserApi.instance.loginWithKakaoTalk()
          : await UserApi.instance.loginWithKakaoAccount();

      print('카카오 로그인 성공: ${token.accessToken}');

      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/homepage');
    } catch (e, stack) {
      print('카카오 로그인 실패: $e');
      print('스택 트레이스: $stack');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('카카오 로그인 실패: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            children: [
              const SizedBox(height: 96),
              Center(
                child: SvgPicture.asset(
                  'assets/onboarding/login/loginLogo.svg',
                  width: 135,
                ),
              ),
              const Spacer(),
              Column(
                children: [
                  _loginButton(
                    'assets/onboarding/login/kakaoLoginButton.svg',
                    onPressed: _handleKakaoLogin,
                  ),
                  const SizedBox(height: 12),
                  _loginButton('assets/onboarding/login/appleLoginButton.svg'),
                  const SizedBox(height: 12),
                  _loginButton(
                    'assets/onboarding/login/googleLoginButton.svg',
                    onPressed: _handleGoogleSignIn,
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () {
                      Navigator.pushReplacementNamed(context, '/homepage');
                    }, // guest login
                    child: const Text(
                      '비회원으로 둘러보기',
                      style: TextStyle(
                        color: Color(0xff9a9a9a),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 56),
            ],
          ),
        ),
      ),
    );
  }

  Widget _loginButton(String assetPath, {VoidCallback? onPressed}) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: onPressed ?? () {},
        style: ElevatedButton.styleFrom(
          padding: EdgeInsets.zero,
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child:
              assetPath.endsWith('.svg')
                  ? SvgPicture.asset(assetPath, fit: BoxFit.cover)
                  : Image.asset(assetPath, fit: BoxFit.cover),
        ),
      ),
    );
  }
}
