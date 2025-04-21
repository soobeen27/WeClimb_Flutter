import 'dart:io';
import 'package:weclimb_revive/core/dicontainer/dicontainer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weclimb_revive/domain/usecase/user/user_info_usecase.dart';
import 'package:weclimb_revive/domain/usecase/user/user_info_update_usecase.dart';
import 'package:weclimb_revive/presentation/providers/user_provider.dart';

class ProfileSettingState {
  final TextEditingController nicknameController;
  final TextEditingController heightController;
  final TextEditingController reachController;
  final bool isValidNickname;

  ProfileSettingState({
    required this.nicknameController,
    required this.heightController,
    required this.reachController,
    required this.isValidNickname,
  });

  ProfileSettingState copyWith({
    TextEditingController? nicknameController,
    TextEditingController? heightController,
    TextEditingController? reachController,
    bool? isValidNickname,
    String? profileImageUrl,
    String? homeGym,
  }) {
    return ProfileSettingState(
      nicknameController: nicknameController ?? this.nicknameController,
      heightController: heightController ?? this.heightController,
      reachController: reachController ?? this.reachController,
      isValidNickname: isValidNickname ?? this.isValidNickname,
    );
  }
}

class ProfileSettingViewModel extends Notifier<ProfileSettingState> {
  @override
  ProfileSettingState build() {
    final nicknameController = TextEditingController();
    final heightController = TextEditingController();
    final reachController = TextEditingController();

    nicknameController.addListener(_validateNickname);

    final initialState = ProfileSettingState(
      nicknameController: nicknameController,
      heightController: heightController,
      reachController: reachController,
      isValidNickname: false,
    );

    ref.onDispose(() {
      dispose();
    });

    return initialState;
  }

  Future<void> refreshUserInfo() async {
    final user = await ref.read(userInfoUsecaseProvider).execute();
    if (user != null) {

      state.nicknameController.text = user.userName;
      state.heightController.text = user.height?.toString() ?? '';
      state.reachController.text = user.armReach?.toString() ?? '';

      state = state.copyWith(
      nicknameController: state.nicknameController,
      heightController: state.heightController,
      reachController: state.reachController,
      profileImageUrl: user.profileImageUrl,
      homeGym: user.homeGym,
      );
    }
  }

  void _validateNickname() {
    final text = state.nicknameController.text;
    final regExp = RegExp(r'^[a-zA-Z0-9가-힣]{2,12}$');
    final isValid = regExp.hasMatch(text);

    if (isValid != state.isValidNickname) {
      state = state.copyWith(isValidNickname: isValid);
    }
  }

  bool get isInputComplete {
    return state.nicknameController.text.isNotEmpty &&
        state.heightController.text.isNotEmpty &&
        state.reachController.text.isNotEmpty;
  }

  void dispose() {
    state.nicknameController.dispose();
    state.heightController.dispose();
    state.reachController.dispose();
  }

  void updateHomeGym(String homeGym) async {
  await ref.read(userInfoUpdateUsecaseProvider).execute<String>(homeGym, 'homeGym');
  state = state.copyWith(homeGym: homeGym);
  }

  Future<void> uploadProfileImage(File file) async {
    final url = await ref.read(userProfileImageUpdateUsecaseProvider).execute(file);
    await ref.read(userProvider.notifier).updateUserProfileImage(url);
    state = state.copyWith(profileImageUrl: url);
    // await ref.read(userInfoUpdateUsecaseProvider).execute<String>(url, 'profileImageUrl');
  }

  Future<void> saveProfileInfo() async {
    final nickname = state.nicknameController.text;
    final height = int.tryParse(state.heightController.text);
    final reach = int.tryParse(state.reachController.text);

    if (nickname.isNotEmpty) {
      await ref.read(userProvider.notifier).updateUserName(nickname);
    }

    if (height != null) {
      await ref.read(userProvider.notifier).updateUserHeight(height);
    }

    if (reach != null) {
      await ref.read(userProvider.notifier).updateUserArmReach(reach);
    }
  }
}

final profileSettingViewModelProvider =
    NotifierProvider<ProfileSettingViewModel, ProfileSettingState>(() => ProfileSettingViewModel());