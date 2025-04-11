import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:weclimb_revive/core/dicontainer/dicontainer.dart';
import 'package:weclimb_revive/domain/usecase/user/marketing_agreement_usecase.dart';

final privacyPolicyProvider =
    StateNotifierProvider<PrivacyPolicyNotifier, PrivacyPolicyState>(
        (ref) => PrivacyPolicyNotifier());

class PrivacyPolicyState {
  final bool allChecked;
  final bool termsChecked;
  final bool personalInfoChecked;
  final bool snsChecked;

  PrivacyPolicyState({
    required this.allChecked,
    required this.termsChecked,
    required this.personalInfoChecked,
    required this.snsChecked,
  });

  PrivacyPolicyState copyWith({
    bool? allChecked,
    bool? termsChecked,
    bool? personalInfoChecked,
    bool? snsChecked,
  }) {
    return PrivacyPolicyState(
      allChecked: allChecked ?? this.allChecked,
      termsChecked: termsChecked ?? this.termsChecked,
      personalInfoChecked: personalInfoChecked ?? this.personalInfoChecked,
      snsChecked: snsChecked ?? this.snsChecked,
    );
  }
}

class PrivacyPolicyNotifier extends StateNotifier<PrivacyPolicyState> {
  PrivacyPolicyNotifier()
      : super(PrivacyPolicyState(
          allChecked: false,
          termsChecked: false,
          personalInfoChecked: false,
          snsChecked: false,
        ));

  void toggleAll(bool value) {
    state = state.copyWith(
      allChecked: value,
      termsChecked: value,
      personalInfoChecked: value,
      snsChecked: value
    );
  }

  void toggleTerms() {
    final newTerms = !state.termsChecked;
    final newAll = newTerms && state.personalInfoChecked && state.snsChecked;
    state = state.copyWith(termsChecked: newTerms, allChecked: newAll);
  }

  void togglePersonalInfo() {
    final newPersonal = !state.personalInfoChecked;
    final newAll = state.termsChecked && newPersonal && state.snsChecked;
    state = state.copyWith(personalInfoChecked: newPersonal, allChecked: newAll);
  }

  void toggleSns() async {
    final newSns = !state.snsChecked;
    final newAll = state.termsChecked && state.personalInfoChecked;
    state = state.copyWith(snsChecked: newSns, allChecked: newAll);

    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (firebaseUser != null) {
      final uid = firebaseUser.uid;
      final container = ProviderContainer();
      final updateMarketingAgreementUseCase = container.read(marketingAgreementUseCaseProvider);
      await updateMarketingAgreementUseCase(uid: uid, agreement: newSns);
    }
  }
}

class PrivacyPolicyPage extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(privacyPolicyProvider);
    final notifier = ref.read(privacyPolicyProvider.notifier);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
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
                "이용약관에\n동의해주세요",
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 30),
              CustomCheckboxRow(
                checked: state.allChecked,
                text: "모두 동의",
                onTap: () => notifier.toggleAll(!state.allChecked),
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
                      checked: state.termsChecked,
                      text: "이용약관(필수)",
                      onTap: notifier.toggleTerms,
                    ),
                    CustomCheckboxRow(
                      checked: state.personalInfoChecked,
                      text: "개인정보 수집 및 이용에 대한 동의(필수)",
                      indent: true,
                      onTap: notifier.togglePersonalInfo,
                    ),
                    CustomCheckboxRow(
                      checked: state.snsChecked,
                      text: "SNS 광고성 정보 수신 동의(선택)",
                      onTap: notifier.toggleSns,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () async {
                      final url = Uri.parse("https://iosclimber.notion.site/104292bf48c947b2b3b7a8cacdf1d130");
                      if (await canLaunchUrl(url)) {
                        await launchUrl(url, mode: LaunchMode.externalApplication);
                      }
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
                    onTap: () async {
                      final url = Uri.parse("https://iosclimber.notion.site/146cdb8937944e18a0e055c892c52928");
                      if (await canLaunchUrl(url)) {
                        await launchUrl(url, mode: LaunchMode.externalApplication);
                      }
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
                onPressed: state.termsChecked && state.personalInfoChecked
                    ? () => Navigator.of(context).pushNamed('/signupcompletepage')
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: state.termsChecked && state.personalInfoChecked
                      ? Colors.black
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