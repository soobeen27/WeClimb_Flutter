import 'package:weclimb_revive/core/dicontainer/dicontainer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weclimb_revive/domain/usecase/user/user_info_usecase.dart';
import 'package:weclimb_revive/domain/usecase/user/user_info_update_usecase.dart';

class ProfileSettingState {
  final TextEditingController nicknameController;
  final TextEditingController heightController;
  final TextEditingController reachController;
  final bool isValidNickname;
  final String? profileImageUrl;
  final String? homeGym;

  ProfileSettingState({
    required this.nicknameController,
    required this.heightController,
    required this.reachController,
    required this.isValidNickname,
    this.profileImageUrl,
    this.homeGym,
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
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      homeGym: homeGym ?? this.homeGym,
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

    // Initial placeholder state
    final initialState = ProfileSettingState(
      nicknameController: nicknameController,
      heightController: heightController,
      reachController: reachController,
      isValidNickname: false,
      profileImageUrl: null,
      homeGym: null,
    );

    // Load user data after initial build
    Future.microtask(() async {
      final user = await ref.read(userInfoUsecaseProvider).execute();
      print('[DEBUG] user loaded: ${user?.userName}, homeGym: ${user?.homeGym}');
      if (user != null) {
        nicknameController.text = user.userName;
        if (user.height != null) {
          heightController.text = user.height.toString();
        }
        if (user.armReach != null) {
          reachController.text = user.armReach.toString();
        }

        state = state.copyWith(
          profileImageUrl: user.profileImageUrl,
          homeGym: user.homeGym ?? '',
        );
      }
    });

    ref.onDispose(() {
      dispose();
    });

    return initialState;
  }

  Future<void> refreshUserInfo() async {
    final user = await ref.read(userInfoUsecaseProvider).execute();
    if (user != null) {
      final nicknameController = TextEditingController(text: user.userName);
      final heightController = TextEditingController(text: user.height?.toString() ?? '');
      final reachController = TextEditingController(text: user.armReach?.toString() ?? '');

      nicknameController.addListener(_validateNickname);

      state = state.copyWith(
        nicknameController: nicknameController,
        heightController: heightController,
        reachController: reachController,
        profileImageUrl: user.profileImageUrl,
        homeGym: user.homeGym ?? '',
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

  void updateHomeGym(String name) {
    state = state.copyWith(homeGym: name);
  }

  void setProfileImageUrl(String url) {
    state = state.copyWith(profileImageUrl: url);
  }

  Future<void> saveProfileInfo() async {
    final userInfoUpdateUsecase = ref.read(userInfoUpdateUsecaseProvider);

    final nickname = state.nicknameController.text;
    final heightText = state.heightController.text;
    final reachText = state.reachController.text;

    if (nickname.isNotEmpty) {
      await userInfoUpdateUsecase.execute<String>(nickname, 'userName');
    }

    final height = int.tryParse(heightText);
    if (height != null) {
      await userInfoUpdateUsecase.execute<int>(height, 'height');
    }

    final armReach = int.tryParse(reachText);
    if (armReach != null) {
      await userInfoUpdateUsecase.execute<int>(armReach, 'armReach');
    }

    if (state.homeGym != null) {
      await userInfoUpdateUsecase.execute<String>(state.homeGym!, 'homeGym');
    }
  }
}

final profileSettingViewModelProvider =
    NotifierProvider<ProfileSettingViewModel, ProfileSettingState>(() => ProfileSettingViewModel());