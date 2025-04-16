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

  ProfileSettingState({
    required this.nicknameController,
    required this.heightController,
    required this.reachController,
    required this.isValidNickname,
    this.profileImageUrl,
  });

  ProfileSettingState copyWith({
    TextEditingController? nicknameController,
    TextEditingController? heightController,
    TextEditingController? reachController,
    bool? isValidNickname,
    String? profileImageUrl,
  }) {
    return ProfileSettingState(
      nicknameController: nicknameController ?? this.nicknameController,
      heightController: heightController ?? this.heightController,
      reachController: reachController ?? this.reachController,
      isValidNickname: isValidNickname ?? this.isValidNickname,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
    );
  }
}

class ProfileSettingViewModel extends Notifier<ProfileSettingState> {
  @override
  ProfileSettingState build() {
    final nicknameController = TextEditingController();
    final heightController = TextEditingController();
    final reachController = TextEditingController();

    final userReadUseCase = ref.read(userInfoUsecaseProvider);

    userReadUseCase.execute().then((user) {
      if (user != null) {
        nicknameController.text = user.userName;
        if (user.height != null) {
          heightController.text = user.height.toString();
        }
        if (user.armReach != null) {
          reachController.text = user.armReach.toString();
        }
      }
    });

    nicknameController.addListener(_validateNickname);

    ref.onDispose(() {
      dispose();
    });

    return ProfileSettingState(
      nicknameController: nicknameController,
      heightController: heightController,
      reachController: reachController,
      isValidNickname: false,
      profileImageUrl: null,
    );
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

  void updateProfileImageUrl(String url) {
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
  }
}

final profileSettingViewModelProvider =
    NotifierProvider<ProfileSettingViewModel, ProfileSettingState>(() => ProfileSettingViewModel());