import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final userInfoInputViewModelProvider = StateNotifierProvider<UserInfoInputViewModel, UserInfoInputState>((ref) {
  return UserInfoInputViewModel();
});

class UserInfoInputState {
  final TextEditingController nicknameController;
  final TextEditingController heightController;
  final TextEditingController reachController;
  final bool isValidNickname;

  UserInfoInputState({
    required this.nicknameController,
    required this.heightController,
    required this.reachController,
    required this.isValidNickname,
  });

  UserInfoInputState copyWith({
    TextEditingController? nicknameController,
    TextEditingController? heightController,
    TextEditingController? reachController,
    bool? isValidNickname,
  }) {
    return UserInfoInputState(
      nicknameController: nicknameController ?? this.nicknameController,
      heightController: heightController ?? this.heightController,
      reachController: reachController ?? this.reachController,
      isValidNickname: isValidNickname ?? this.isValidNickname,
    );
  }
}

class UserInfoInputViewModel extends StateNotifier<UserInfoInputState> {
  UserInfoInputViewModel()
      : super(UserInfoInputState(
          nicknameController: TextEditingController(),
          heightController: TextEditingController(),
          reachController: TextEditingController(),
          isValidNickname: false,
        )) {
    state.nicknameController.addListener(_validateNickname);
  }

  @override
  void dispose() {
    state.nicknameController.dispose();
    state.heightController.dispose();
    state.reachController.dispose();
    super.dispose();
  }

  void _validateNickname() {
    final text = state.nicknameController.text;
    final regExp = RegExp(r'^[a-zA-Z0-9가-힣]{2,12}$');
    final isValid = regExp.hasMatch(text);
    
    if (isValid != state.isValidNickname) {
      state = state.copyWith(isValidNickname: isValid);
    }
  }

  bool validateNickname(String text) {
    final regExp = RegExp(r'^[a-zA-Z0-9가-힣]{2,12}$');
    return regExp.hasMatch(text);
  }

  void handleNext() {
    print("다음!");
  }
} 