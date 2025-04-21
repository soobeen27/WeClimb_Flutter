import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:url_launcher/url_launcher_string.dart';
import 'preferences_view_model.dart';

class PreferencesPage extends ConsumerWidget {
  const PreferencesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('설정', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        children: [
          _buildSectionHeader('계정'),
          _buildListTile(context, '프로필 편집', onTap: () {
            Navigator.pushNamed(context, '/profilesettingpage');
          }),
          _buildSectionHeader('정책'),
          _buildListTile(context, '위클 인스타그램 바로가기', onTap: () {
            launchUrlString('https://www.instagram.com/weclimb_official/');
          }),
          _buildListTile(context, '별점 5점주고 위클 사랑받기', onTap: () {
            // Do nothing or navigate to placeholder
          }),
          _buildListTile(context, '하고 싶은 말, 원하는 기능, 이상한 오류 전달하기', onTap: () {
            launchUrlString('https://smore.im/form/SJzhMCAciD');
          }),
          _buildListTile(context, '이용 약관', onTap: () {
            launchUrlString('https://iosclimber.notion.site/104292bf48c947b2b3b7a8cacdf1d130');
          }),
          _buildListTile(context, '개인정보 처리방침', onTap: () {
            launchUrlString('https://iosclimber.notion.site/146cdb8937944e18a0e055c892c52928');
          }),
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

  Widget _buildSectionHeader(String title) {
    return Container(
      color: const Color(0xffF4F4F4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Text(
        title,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      ),
    );
  }

  Widget _buildListTile(BuildContext context, String title, {VoidCallback? onTap}) {
    return ListTile(
      title: Text(title, style: const TextStyle(fontSize: 16)),
      onTap: onTap,
    );
  }
}