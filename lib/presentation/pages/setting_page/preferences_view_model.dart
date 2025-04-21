import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:kakao_flutter_sdk_user/kakao_flutter_sdk_user.dart' hide User;
import 'package:weclimb_revive/presentation/providers/user_provider.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

class PreferencesViewModel extends Notifier<void> {
  late final Ref _ref;

  @override
  void build() {
    _ref = ref;
  }

  Future<void> signOut(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
      
      _ref.invalidate(userProvider);
      
    Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
  }

  Future<void> deleteAccount(BuildContext context) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final providerId = user.providerData.first.providerId;
      bool success = false;

      if (providerId == 'password') {
        success = await _reauthenticateWithPassword(context, user);
      } else if (providerId == 'google.com') {
        success = await _reauthenticateWithGoogle(context, user);
      } else if (providerId == 'apple.com') {
        success = await _reauthenticateWithApple(context, user);
      } else if (providerId == 'oidc.kakao') {
        success = await _reauthenticateWithKakao(context, user);
}

      if (!success) return;

      final uid = user.uid;

      await FirebaseFirestore.instance.collection('users').doc(uid).delete();

      await user.delete();

      _ref.invalidate(userProvider);

      Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
    } catch (e) {
      print('회원 탈퇴 실패: $e');
      _showErrorDialog(context, '회원 탈퇴에 실패했습니다. 다시 시도해주세요.');
    }
  }

  Future<bool> _reauthenticateWithPassword(BuildContext context, User user) async {
    final email = user.email;
    if (email == null) return false;

    final passwordController = TextEditingController();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('비밀번호 확인'),
        content: TextField(
          controller: passwordController,
          obscureText: true,
          decoration: const InputDecoration(labelText: '비밀번호를 입력하세요'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('취소')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('확인')),
        ],
      ),
    );

    if (confirm != true) return false;

    try {
      final credential = EmailAuthProvider.credential(
        email: email,
        password: passwordController.text,
      );

      await user.reauthenticateWithCredential(credential);
      return true;
    } catch (e) {
      print('이메일 재인증 실패: $e');
      _showErrorDialog(context, '비밀번호가 올바르지 않습니다.');
      return false;
    }
  }

  Future<bool> _reauthenticateWithGoogle(BuildContext context, User user) async {
    try {
      final googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) return false;

      final googleAuth = await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      await user.reauthenticateWithCredential(credential);
      return true;
    } catch (e) {
      print('구글 재인증 실패: $e');
      _showErrorDialog(context, 'Google 계정 재인증에 실패했습니다.');
      return false;
    }
  }

  Future<bool> _reauthenticateWithApple(BuildContext context, User user) async {
    try {
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [AppleIDAuthorizationScopes.email, AppleIDAuthorizationScopes.fullName],
      );

      final oauthCredential = OAuthProvider("apple.com").credential(
        idToken: appleCredential.identityToken,
      );

      await user.reauthenticateWithCredential(oauthCredential);
      return true;
    } catch (e) {
      print('애플 재인증 실패: $e');
      _showErrorDialog(context, 'Apple 계정 재인증에 실패했습니다.');
      return false;
    }
  }

  Future<bool> _reauthenticateWithKakao(BuildContext context, User user) async {
  try {
    OAuthToken token;
    if (await isKakaoTalkInstalled()) {
      token = await UserApi.instance.loginWithKakaoTalk();
    } else {
      token = await UserApi.instance.loginWithKakaoAccount();
    }

    final accessToken = token.accessToken;
    final idToken = token.idToken;

    if (accessToken == null || idToken == null) {
      _showErrorDialog(context, '카카오 토큰을 가져오지 못했습니다.');
      return false;
    }

    final credential = OAuthProvider("oidc.kakao").credential(
      accessToken: accessToken,
      idToken: idToken,
    );

    await user.reauthenticateWithCredential(credential);
    return true;
  } catch (e) {
    print('카카오 재인증 실패: $e');
    _showErrorDialog(context, '카카오 계정 재인증에 실패했습니다.');
    return false;
  }
}

  void _showErrorDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('오류'),
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('확인')),
        ],
      ),
    );
  }
}

final preferencesViewModelProvider =
    NotifierProvider<PreferencesViewModel, void>(() => PreferencesViewModel());