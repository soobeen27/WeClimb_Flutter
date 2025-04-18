import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'preferences_view_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PreferencesViewModel extends Notifier<void> {
  late final Ref _ref;

  @override
  void build() {
    _ref = ref;
  }

  Future<void> signOut(BuildContext context) async {
    await FirebaseAuth.instance.signOut();

    Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
  }

  Future<void> deleteAccount(BuildContext context) async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user != null) {
        final uid = user.uid;

        // Firestore에서 유저 데이터 삭제
        await FirebaseFirestore.instance.collection('users').doc(uid).delete();

        // Firebase Auth에서 유저 계정 삭제
        await user.delete();

        // 로그인 화면으로 이동
        Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
      }
    } catch (e) {
      print('회원 탈퇴 실패: $e');
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('오류'),
          content: const Text('회원 탈퇴에 실패했습니다. 다시 시도해주세요.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('확인'),
            ),
          ],
        ),
      );
    }
  }
}

final preferencesViewModelProvider =
    NotifierProvider<PreferencesViewModel, void>(() => PreferencesViewModel());

class PreferencesPage extends ConsumerWidget {
  const PreferencesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Preferences'),
      ),
      body: ListView(
        children: [
          _buildListTile(context, '로그아웃', onTap: () {
            ref.read(preferencesViewModelProvider.notifier).signOut(context);
          }),
          _buildListTile(context, '회원 탈퇴', onTap: () async {
            final shouldDelete = await showDialog<bool>(
              context: context,
              builder: (_) => AlertDialog(
                title: const Text('회원 탈퇴'),
                content: const Text('정말로 탈퇴하시겠습니까?'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('취소')),
                  TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('확인')),
                ],
              ),
            );

            if (shouldDelete == true) {
              await ref.read(preferencesViewModelProvider.notifier).deleteAccount(context);
            }
          }),
        ],
      ),
    );
  }

  Widget _buildListTile(BuildContext context, String title, {VoidCallback? onTap}) {
    return ListTile(
      title: Text(title),
      onTap: onTap,
    );
  }
}