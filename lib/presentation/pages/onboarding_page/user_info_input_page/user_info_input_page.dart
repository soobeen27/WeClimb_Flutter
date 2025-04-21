import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weclimb_revive/presentation/pages/onboarding_page/user_info_input_page/user_info_input_view_model.dart';

class UserInfoInputPage extends ConsumerWidget {
  const UserInfoInputPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewModel = ref.watch(userInfoInputViewModelProvider.notifier);
    final state = ref.watch(userInfoInputViewModelProvider);

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: Colors.white,
        body: SafeArea(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: Image.asset(
                        'assets/images/appIcon.png',
                        width: 60,
                        height: 60,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                const Text(
                  '여러분을\n소개해주세요!',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 32),

                _buildLabeledField(
                  context,
                  label: '닉네임',
                  controller: state.nicknameController,
                  hint: '닉네임을 입력해주세요',
                  counter: true,
                ),
                const SizedBox(height: 20),

                _buildLabeledField(
                  context,
                  label: '신장',
                  controller: state.heightController,
                  hint: '신장을 입력해주세요',
                  suffix: 'cm',
                ),
                const SizedBox(height: 20),

                _buildLabeledField(
                  context,
                  label: '암리치',
                  controller: state.reachController,
                  hint: '리치를 모르면 0을 적어주세요',
                  suffix: 'cm',
                ),

                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: state.isValidNickname
                        ? () async {
                            final result = await viewModel.handleNext();
                            if (result == true && context.mounted) {
                              Navigator.of(context).pushNamed('/privacypolicy');
                            }
                          }
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: state.isValidNickname ? Colors.black : Colors.grey[300],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      '다음',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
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
    return Column(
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
              maxLength: counter ? 10 : null,
              keyboardType: suffix == 'cm' ? TextInputType.number : TextInputType.text,
              inputFormatters: label == '닉네임'
                  ? [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9\uac00-\ud7a3\u3131-\u318E]'))]
                  : [FilteringTextInputFormatter.digitsOnly],
              onSubmitted: (_) => FocusScope.of(context).unfocus(),
              decoration: InputDecoration(
                hintText: hint,
                filled: true,
                fillColor: const Color(0xffF9F9F9),
                counterText: '',
                suffixText: suffix,
                suffixStyle: const TextStyle(color: Colors.grey),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
            ),
            if (counter)
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Text(
                  '${controller.text.length} / 10',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ),
          ],
        ),
      ],
    );
  }
}