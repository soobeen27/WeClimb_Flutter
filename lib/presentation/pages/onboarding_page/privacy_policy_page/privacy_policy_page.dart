import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class PrivacyPolicyPage extends StatefulWidget {
  @override
  _PrivacyPolicyPageState createState() => _PrivacyPolicyPageState();
}

class _PrivacyPolicyPageState extends State<PrivacyPolicyPage> {
  bool allChecked = false;
  bool termsChecked = false;
  bool personalInfoChecked = false;
  bool snsChecked = false;

  void updateAllChecked(bool? value) {
    setState(() {
      allChecked = value ?? false;
      termsChecked = allChecked;
      personalInfoChecked = allChecked;
      snsChecked = allChecked;
    });
  }

  void updateIndividualCheck() {
    setState(() {
      allChecked = termsChecked && personalInfoChecked && snsChecked;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),

            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Image.asset(
                    'assets/images/appIcon.png',
                    width: 60,
                    height: 60,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  "이용약관에\n동의해주세요",
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 30),

            CustomCheckboxRow(
              checked: allChecked,
              text: "모두 동의",
              onTap: () {
                updateAllChecked(!allChecked);
              },
            ),

            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  CustomCheckboxRow(
                    checked: termsChecked,
                    text: "이용약관(필수)",
                    onTap: () {
                      setState(() => termsChecked = !termsChecked);
                      updateIndividualCheck();
                    },
                  ),
                  CustomCheckboxRow(
                    checked: personalInfoChecked,
                    text: "개인정보 수집 및 이용에 대한 동의(필수)",
                    indent: true,
                    onTap: () {
                      setState(() => personalInfoChecked = !personalInfoChecked);
                      updateIndividualCheck();
                    },
                  ),
                  CustomCheckboxRow(
                    checked: snsChecked,
                    text: "SNS 광고성 정보 수신 동의(선택)",
                    onTap: () {
                      setState(() => snsChecked = !snsChecked);
                      updateIndividualCheck();
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () {
                    print("이용약관 클릭");
                  },
                  child: const Text(
                    "이용약관",
                    style: TextStyle(
                      color: Colors.blue,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: () {
                    print("개인정보보호방침 클릭");
                  },
                  child: const Text(
                    "개인정보보호방침",
                    style: TextStyle(
                      color: Colors.blue,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),

            const Spacer(),

            ElevatedButton(
              onPressed: termsChecked && personalInfoChecked
                  ? () {
                      print("다음 단계 진행");
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: termsChecked && personalInfoChecked
                    ? Colors.transparent
                    : Colors.grey[300],
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text("다음", style: TextStyle(color: Colors.white)),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class CustomCheckboxRow extends StatelessWidget {
  final bool checked;
  final VoidCallback onTap;
  final String text;
  final bool indent;

  const CustomCheckboxRow({
    super.key,
    required this.checked,
    required this.onTap,
    required this.text,
    this.indent = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: indent ? 20 : 0, bottom: 8),
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.translucent,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SvgPicture.asset(
              checked
                  ? 'assets/onboarding/privacyPolicy/PrivacyPolicy_Check.svg'
                  : 'assets/onboarding/privacyPolicy/PrivacyPolicy_NonCheck.svg',
              width: 24,
              height: 24,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}