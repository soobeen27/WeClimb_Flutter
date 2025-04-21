import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart' hide User;
import 'package:kakao_flutter_sdk_user/kakao_flutter_sdk_user.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:weclimb_revive/presentation/pages/onboarding_page/privacy_policy_page/privacy_policy_page.dart';
import 'package:weclimb_revive/presentation/pages/onboarding_page/user_info_input_page/user_info_input_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

final loginViewModelProvider = StateNotifierProvider<LoginViewModel, void>((ref) {
  return LoginViewModel();
});

class LoginViewModel extends StateNotifier<void> {
  LoginViewModel() : super(null);

  Future<UserCredential?> signInWithKakao() async {
    try {
      OAuthToken token;
      if (await isKakaoTalkInstalled()) {
        token = await UserApi.instance.loginWithKakaoTalk();
      } else {
        token = await UserApi.instance.loginWithKakaoAccount();
      }

      final idToken = token.idToken;
      final accessToken = token.accessToken;

      if (idToken == null || accessToken == null) {
        throw Exception('카카오 토큰을 가져올 수 없습니다.');
      }

      final credential = OAuthProvider("oidc.kakao").credential(
        idToken: idToken,
        accessToken: accessToken,
      );

      final userCredential = await FirebaseAuth.instance.signInWithCredential(credential);
      debugPrint('Firebase UID (카카오): ${userCredential.user?.uid}');
      return userCredential;
    } catch (error) {
      debugPrint('카카오 로그인 실패(내부): $error');
      return null;
    }
  }

    Future<UserCredential?> handleGoogleLogin(BuildContext context) async {
    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) return null;

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await FirebaseAuth.instance.signInWithCredential(credential);
      debugPrint('Firebase UID (구글): ${userCredential.user?.uid}');
      return userCredential;
    } catch (error) {
      if (context.mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('구글 로그인 실패: $error')),
          );
        });
      }
      return null;
    }
  }

    Future<UserCredential?> handleAppleLogin(BuildContext context) async {
    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [AppleIDAuthorizationScopes.email, AppleIDAuthorizationScopes.fullName],
      );

      final oauthCredential = OAuthProvider('apple.com').credential(
        idToken: credential.identityToken,
        accessToken: credential.authorizationCode,
      );

      final userCredential = await FirebaseAuth.instance.signInWithCredential(oauthCredential);
      debugPrint('Firebase UID (애플): ${userCredential.user?.uid}');
      return userCredential;
    } catch (error) {
      if (context.mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('애플 로그인 실패: $error')),
          );
        });
      }
      return null;
    }
  }

  // Future<void> handleGoogleLogin(BuildContext context) async {
  //   try {
  //     final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
  //     if (googleUser == null) return;

  //     final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
  //     final credential = GoogleAuthProvider.credential(
  //       accessToken: googleAuth.accessToken,
  //       idToken: googleAuth.idToken,
  //     );

  //     final userCredential = await FirebaseAuth.instance.signInWithCredential(credential);
  //     final uid = userCredential.user?.uid;
  //     if (uid == null) throw Exception('구글 로그인 실패: UID 없음');

  //     final userDoc = await FirebaseFirestore.instance.collection('users').doc(uid).get();

  //     if (context.mounted) {
  //       if (userDoc.exists) {
  //         Navigator.pushNamedAndRemoveUntil(context, '/homepage', (route) => false);
  //       } else {
  //         Navigator.pushNamedAndRemoveUntil(context, '/userinfoinput', (route) => false);
  //       }
  //     }
  //   } catch (error) {
  //     if (context.mounted) {
  //       WidgetsBinding.instance.addPostFrameCallback((_) {
  //         ScaffoldMessenger.of(context).showSnackBar(
  //           SnackBar(content: Text('구글 로그인 실패: $error')),
  //         );
  //       });
  //     }
  //   }
  // }

  // Future<void> handleAppleLogin(BuildContext context) async {
  //   try {
  //     final credential = await SignInWithApple.getAppleIDCredential(
  //       scopes: [
  //         AppleIDAuthorizationScopes.email,
  //         AppleIDAuthorizationScopes.fullName,
  //       ],
  //     );

  //     final oauthCredential = OAuthProvider('apple.com').credential(
  //       idToken: credential.identityToken,
  //       accessToken: credential.authorizationCode,
  //     );

  //     final userCredential = await FirebaseAuth.instance.signInWithCredential(oauthCredential);
  //     final uid = userCredential.user?.uid;
  //     if (uid == null) throw Exception('애플 로그인 실패: UID 없음');

  //     final userDoc = await FirebaseFirestore.instance.collection('users').doc(uid).get();

  //     if (context.mounted) {
  //       if (userDoc.exists) {
  //         Navigator.pushNamedAndRemoveUntil(context, '/homepage', (route) => false);
  //       } else {
  //         Navigator.pushNamedAndRemoveUntil(context, '/userinfoinput', (route) => false);
  //       }
  //     }
  //   } catch (error) {
  //     if (context.mounted) {
  //       WidgetsBinding.instance.addPostFrameCallback((_) {
  //         ScaffoldMessenger.of(context).showSnackBar(
  //           SnackBar(content: Text('애플 로그인 실패: $error')),
  //         );
  //       });
  //     }
  //   }
  // }

  void handlePrivacyPolicy(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PrivacyPolicyPage(),
      ),
    );
  }
}