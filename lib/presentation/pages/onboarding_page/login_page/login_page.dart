import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:weclimb_revive/presentation/pages/onboarding_page/login_page/login_view_model.dart';

class LoginPage extends ConsumerWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewModel = ref.watch(loginViewModelProvider.notifier);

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
                    onPressed: () => viewModel.handleKakaoLogin(context),
                  ),
                  const SizedBox(height: 12),
                  _loginButton('assets/onboarding/login/appleLoginButton.svg',
                      onPressed: () => viewModel.handleAppleLogin(context)),
                  const SizedBox(height: 12),
                  _loginButton(
                    'assets/onboarding/login/googleLoginButton.svg',
                    onPressed: () => viewModel.handleGoogleLogin(context),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pushReplacementNamed('/homepage');
                    },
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