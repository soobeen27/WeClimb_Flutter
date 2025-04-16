import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:weclimb_revive/presentation/pages/profile_page/profile_setting_view_model.dart';

class ProfileSettingPage extends ConsumerWidget {
  const ProfileSettingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(profileSettingViewModelProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: SvgPicture.asset(
            'assets/icons/chevronLeftIcon.svg',
            width: 24,
            height: 24,
            color: Colors.black,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          '프로필 편집',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              const SizedBox(height: 24),
              Center(
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFFE0E0E0),
                  ),
                  child: const Icon(Icons.photo, size: 40, color: Colors.white),
                ),
              ),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                color: const Color(0xFFF5F5F5),
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                child: const Text(
                  '프로필',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
              _FieldInput(
                label: '닉네임',
                hint: '닉네임을 입력해주세요',
                unit: '',
                isRequired: true,
                controller: state.nicknameController,
              ),
              _FieldInput(
                label: '신장',
                hint: '신장을 입력해주세요',
                unit: 'cm',
                isRequired: true,
                controller: state.heightController,
              ),
              _FieldInput(
                label: '암리치',
                hint: '리치를 모르면 0을 적어주세요',
                unit: 'cm',
                isRequired: true,
                controller: state.reachController,
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                color: const Color(0xFFF5F5F5),
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                child: const Text(
                  '활동',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
              ListTile(
                title: const Text('홈짐', style: TextStyle(fontWeight: FontWeight.w500)),
                trailing: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('서울숲클라이밍 종로점', style: TextStyle(color: Colors.black54)),
                    Icon(Icons.chevron_right, color: Colors.grey),
                  ],
                ),
                onTap: () {
                  // TODO: 홈짐 선택 페이지로 이동
                },
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              '저장',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ),
    );
  }
}

class _FieldInput extends StatelessWidget {
  final String label;
  final String hint;
  final String unit;
  final bool isRequired;
  final TextEditingController controller;

  const _FieldInput({
    required this.label,
    required this.hint,
    required this.unit,
    required this.isRequired,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              text: label,
              style: const TextStyle(fontSize: 14, color: Colors.black87),
              children: isRequired
                  ? [const TextSpan(text: ' 필수', style: TextStyle(color: Colors.red))]
                  : [],
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            decoration: InputDecoration(
              hintText: hint,
              suffixText: unit.isNotEmpty ? unit : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: const Color(0xFFF5F5F5),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            ),
          ),
        ],
      ),
    );
  }
}