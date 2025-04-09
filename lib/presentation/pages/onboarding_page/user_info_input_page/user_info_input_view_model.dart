import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' hide User;
import 'package:weclimb_revive/domain/usecase/user/save_user_info_usecase.dart';
import 'package:weclimb_revive/core/dicontainer/dicontainer.dart';
import 'package:weclimb_revive/domain/entity/user.dart';

final userInfoInputViewModelProvider = StateNotifierProvider<UserInfoInputViewModel, UserInfoInputState>((ref) {
  return UserInfoInputViewModel(ref.read(saveUserInfoUsecaseProvider));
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
  final SaveUserInfoUsecase _saveUserInfoUsecase;

  UserInfoInputViewModel(this._saveUserInfoUsecase)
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

  Future<bool> handleNext() async {
    final nickname = state.nicknameController.text;
    final heightText = state.heightController.text;
    final reachText = state.reachController.text;

    if (nickname.isEmpty || heightText.isEmpty || reachText.isEmpty) return false;

    final height = int.tryParse(heightText);
    final armReach = int.tryParse(reachText);
    if (height == null || armReach == null) return false;

    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (firebaseUser == null) return false;

    final now = DateTime.now();

    final user = User(
      uid: firebaseUser.uid,
      userName: nickname,
      userRole: 'user',
      marketingAggrement: false,
      height: height,
      armReach: armReach,
      profileImageUrl: null,
      fcmToken: null,
      favoriteGyms: [],
      homeGym: null,
      lastModified: now,
      creationDate: now,
    );

    try {
      await _saveUserInfoUsecase.call(user);
      return true;
    } catch (e) {
      debugPrint('Error saving user info: $e');
      return false;
    }
  }
}