import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:weclimb_revive/domain/usecase/user/user_profile_image_update_usecase.dart';
import 'package:weclimb_revive/domain/usecase/user/user_info_update_usecase.dart';
import 'package:weclimb_revive/presentation/pages/profile_page/profile_setting_view_model.dart';
import 'package:weclimb_revive/presentation/pages/gym_search_page/gym_search_page.dart';
import 'package:weclimb_revive/presentation/providers/user_provider.dart';

class ProfileSettingPage extends ConsumerStatefulWidget {
  const ProfileSettingPage({super.key});

  @override
  ConsumerState<ProfileSettingPage> createState() => _ProfileSettingPageState();
}

class _ProfileSettingPageState extends ConsumerState<ProfileSettingPage> {
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      ref.read(profileSettingViewModelProvider.notifier).refreshUserInfo();
      _initialized = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(profileSettingViewModelProvider);
    final userAsync = ref.watch(userProvider);
    final user = userAsync.asData?.value;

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
          body: GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.translucent,
      child: SafeArea(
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
                    await ref.read(profileSettingViewModelProvider.notifier).uploadProfileImage(file);
                  }
                },
                child: CircleAvatar(
                  radius: 48,
                  backgroundColor: const Color(0xFFE0E0E0),
                  backgroundImage: user?.profileImageUrl != null
                      ? NetworkImage(user!.profileImageUrl!)
                      : null,
                  child: (user?.profileImageUrl ?? '').isEmpty
                      ? const Icon(Icons.photo, size: 40, color: Colors.white)
                      : null,
                ),
              ),
              const SizedBox(height: 24),
              _sectionTitle('프로필'),
              _buildLabeledField(
                label: '닉네임',
                controller: state.nicknameController,
                hint: '닉네임을 입력해주세요',
                counter: true,
              ),
              _buildLabeledField(
                label: '신장',
                controller: state.heightController,
                hint: '신장을 입력해주세요',
            suffix: 'cm',
          ),
          _buildLabeledField(
            label: '암리치',
            controller: state.reachController,
            hint: '리치를 모르면 0을 적어주세요',
            suffix: 'cm',
          ),
          const SizedBox(height: 12),
          _sectionTitle('활동'),
          ListTile(
            title: const Text('홈짐', style: TextStyle(fontWeight: FontWeight.w500)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  (user?.homeGym ?? '').trim().isNotEmpty
                      ? user!.homeGym!.trim()
                      : '선택되지 않음',
                  style: const TextStyle(color: Colors.black54, fontSize: 14),
                ),
                const Icon(Icons.chevron_right, color: Colors.grey),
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
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabeledField({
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
                    ? [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9ㄱ-ㅎㅏ-ㅣ가-힣]'))]
                    : [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  hintText: hint,
                  counterText: '',
                  suffixText: suffix,
                  filled: true,
                  fillColor: Colors.white,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF7F818A)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF7F818A), width: 1.5),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                ),
              ),
              if (counter)
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Text(
                    '${_effectiveTextLength(controller)} / 12',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  int _effectiveTextLength(TextEditingController controller) {
    final composing = controller.value.composing;
    final composingText = composing.isValid
        ? composing.textInside(controller.text)
        : '';
    return controller.text.length + composingText.length;
  }

  Widget _sectionTitle(String title) {
    return Container(
      width: double.infinity,
      color: const Color(0xFFF5F5F5),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      child: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
      ),
    );
  }
}