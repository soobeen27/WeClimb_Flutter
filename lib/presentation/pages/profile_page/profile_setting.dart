import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:weclimb_revive/domain/usecase/user/user_profile_image_update_usecase.dart';
import 'package:weclimb_revive/domain/usecase/user/user_info_update_usecase.dart';
import 'package:weclimb_revive/presentation/pages/profile_page/profile_setting_view_model.dart';
import 'package:weclimb_revive/core/dicontainer/dicontainer.dart';
import 'package:weclimb_revive/presentation/pages/gym_search_page/gym_search_page.dart';

class ProfileSettingPage extends ConsumerWidget {
  const ProfileSettingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(profileSettingViewModelProvider);
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(profileSettingViewModelProvider.notifier).refreshUserInfo();
    });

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
              GestureDetector(
                onTap: () async {
                  final picker = ImagePicker();
                  final pickedFile = await picker.pickImage(source: ImageSource.gallery);
                  if (pickedFile != null) {
                    final file = File(pickedFile.path);
                    final url = await ref.read(userProfileImageUpdateUsecaseProvider).execute(file);
                    await ref.read(userInfoUpdateUsecaseProvider).execute<String>(url, 'profileImageUrl');
                    ref.read(profileSettingViewModelProvider.notifier).setProfileImageUrl(url);
                  }
                },
                child: CircleAvatar(
                  radius: 48,
                  backgroundColor: const Color(0xFFE0E0E0),
                  backgroundImage: state.profileImageUrl != null
                      ? NetworkImage(state.profileImageUrl!)
                      : null,
                  child: state.profileImageUrl == null
                      ? const Icon(Icons.photo, size: 40, color: Colors.white)
                      : null,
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
              _buildLabeledField(
                context,
                label: '닉네임',
                controller: state.nicknameController,
                hint: '닉네임을 입력해주세요',
                counter: true,
              ),
              _buildLabeledField(
                context,
                label: '신장',
                controller: state.heightController,
                hint: '신장을 입력해주세요',
                suffix: 'cm',
              ),
              _buildLabeledField(
                context,
                label: '암리치',
                controller: state.reachController,
                hint: '리치를 모르면 0을 적어주세요',
                suffix: 'cm',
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
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text((state.homeGym ?? '').isNotEmpty ? state.homeGym! : '선택되지 않음',
                        style: TextStyle(color: Colors.black54, fontSize: 14)),
                    Icon(Icons.chevron_right, color: Colors.grey),
                  ],
                ),
                onTap: () async {
                  final selectedGymName = await Navigator.push<String>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const GymSearchPage(searchType: GymSearchType.homeGym),
                    ),
                  );

                  if (selectedGymName != null) {
                    ref.read(profileSettingViewModelProvider.notifier).updateHomeGym(selectedGymName);
                  }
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
            onPressed: state.isValidNickname
                ? () async {
                    await ref.read(profileSettingViewModelProvider.notifier).saveProfileInfo();
                    Navigator.pop(context);
                  }
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: state.isValidNickname ? Colors.black : Colors.grey[300],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              '저장',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabeledField(
    BuildContext context, {
    required String label,
    required TextEditingController controller,
    required String hint,
    bool counter = false,
    String? suffix,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('$label ', style: const TextStyle(fontWeight: FontWeight.w600)),
              const Text('필수', style: TextStyle(color: Colors.red, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 8),
          Stack(
            alignment: Alignment.centerRight,
            children: [
              TextField(
                controller: controller,
                maxLength: counter ? 12 : null,
                keyboardType: suffix == 'cm' ? TextInputType.number : TextInputType.text,
                inputFormatters: label == '닉네임'
                    ? [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9\uac00-\ud7a3\u3131-\u318E]'))]
                    : [FilteringTextInputFormatter.digitsOnly],
                onSubmitted: (_) => FocusScope.of(context).unfocus(),
                decoration: InputDecoration(
                  hintText: hint,
                  filled: true,
                  fillColor: const Color.fromARGB(255, 255, 255, 255),
                  counterText: '',
                  suffixText: suffix,
                  suffixStyle: const TextStyle(color: Color.fromARGB(255, 255, 255, 255)),              
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Color(0xFF7F818A)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Color(0xFF7F818A), width: 1.5),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                ),
              ),
              if (counter)
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Text(
                    '${controller.text.length} / 12',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}