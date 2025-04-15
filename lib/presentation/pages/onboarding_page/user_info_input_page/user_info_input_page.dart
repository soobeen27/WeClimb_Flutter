import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class UserInfoInputPage extends StatefulWidget {
  const UserInfoInputPage({super.key});

  @override
  State<UserInfoInputPage> createState() => _UserInfoInputStatePageUserInfoInputPage();
}

class _UserInfoInputStatePageUserInfoInputPage extends State<UserInfoInputPage> {
  final nicknameController = TextEditingController();
  final heightController = TextEditingController();
  final reachController = TextEditingController();

  @override
  void initState() {
    super.initState();
    nicknameController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    nicknameController.dispose();
    heightController.dispose();
    reachController.dispose();
    super.dispose();
  }

  bool _validateNickname(String text) {
    final regExp = RegExp(r'^[a-zA-Z0-9가-힣]{2,12}$');
    return regExp.hasMatch(text);
  }

  @override
  Widget build(BuildContext context) {
    final isValid = _validateNickname(nicknameController.text);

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
                Image.asset(
                  'assets/images/logo_icon.png',
                  width: 45,
                  height: 48,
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
                  label: '닉네임',
                  controller: nicknameController,
                  hint: '닉네임을 입력해주세요',
                  counter: true,
                ),
                const SizedBox(height: 20),

                _buildLabeledField(
                  label: '신장',
                  controller: heightController,
                  hint: '신장을 입력해주세요',
                  suffix: 'cm',
                ),
                const SizedBox(height: 20),

                _buildLabeledField(
                  label: '암리치',
                  controller: reachController,
                  hint: '리치를 모르면 0을 적어주세요',
                  suffix: 'cm',
                ),

                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: isValid ? () => print("다음!") : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isValid ? Colors.black : Colors.grey[300],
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

  Widget _buildLabeledField({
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
              maxLength: counter ? 12 : null,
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
                  '${controller.text.length} / 12',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ),
          ],
        ),
      ],
    );
  }
}