import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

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
                  _loginButton('assets/onboarding/login/kakaoLoginButton.svg'),
                  const SizedBox(height: 12),
                  _loginButton('assets/onboarding/login/appleLoginButton.svg'),
                  const SizedBox(height: 12),
                  _loginButton(
                    'assets/onboarding/login/googleLoginButton.svg',
                    onPressed: () async {
                      print('구글 로그인 버튼 클릭됨');
                      final GoogleSignIn googleSignIn = GoogleSignIn();
                      try {
                        final GoogleSignInAccount? account = await googleSignIn.signIn();
                        if (account != null) {
                          final GoogleSignInAuthentication auth = await account.authentication;
                          final credential = GoogleAuthProvider.credential(
                            accessToken: auth.accessToken,
                            idToken: auth.idToken,
                          );

                          // Firebase에 로그인
                          final userCredential = await FirebaseAuth.instance.signInWithCredential(credential);
                          print('Firebase 로그인 성공: ${userCredential.user?.displayName}');
                        } else {
                          print('로그인 취소됨');
                        }
                      } catch (error) {
                        print('구글 로그인 오류: $error');
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () {}, // guest login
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
          child: assetPath.endsWith('.svg')
              ? SvgPicture.asset(assetPath, fit: BoxFit.cover)
              : Image.asset(assetPath, fit: BoxFit.cover),
        ),
      ),
    );
  }
}