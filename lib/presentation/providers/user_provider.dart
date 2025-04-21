import 'dart:ffi';

import 'package:weclimb_revive/core/dicontainer/dicontainer.dart';
import 'package:weclimb_revive/domain/entity/user.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weclimb_revive/domain/usecase/user/user_info_update_usecase.dart';
import 'package:weclimb_revive/domain/usecase/user/user_info_usecase.dart';

class _UserNotifier extends AsyncNotifier<User> {
  @override
  Future<User> build() async {
    final user = await ref.read(userInfoUsecaseProvider).execute();
    if (user == null) throw Exception('User not found');
    return user;
  }

  Future<void> setHomeGym(String gymName) async {
    final currentUser = state.value;
    if (currentUser == null) return;

    final updatedUser = currentUser.copyWith(homeGym: gymName);
    await ref.read(userInfoUpdateUsecaseProvider).execute(gymName, 'homeGym');
    state = AsyncData(updatedUser);
  }

  Future<void> addFavoriteGym(String gymName) async {
    final currentUser = state.value;
    if (currentUser == null) return;

    final updatedFavoriteGyms = [...?currentUser.favoriteGyms, gymName];
    final updatedUser = currentUser.copyWith(favoriteGyms: updatedFavoriteGyms);
    await ref
        .read(userInfoUpdateUsecaseProvider)
        .execute(updatedFavoriteGyms, 'favoriteGyms');
    state = AsyncData(updatedUser);
  }

  Future<void>updateUserName(String userName) async {
    final currentUser = state.value;
    if (currentUser == null) return;

    final updatedUser = currentUser.copyWith(userName: userName);
    await ref.read(userInfoUpdateUsecaseProvider).execute(userName, 'userName');
    state = AsyncData(updatedUser);
  }

  Future<void>updateUserHeight(int? height) async {
    final currentUser = state.value;
    if (currentUser == null) return;

    final updatedUser = currentUser.copyWith(height: height);
    await ref.read(userInfoUpdateUsecaseProvider).execute(height, 'height');
    state = AsyncData(updatedUser);
  }

  Future<void>updateUserArmReach(int? armReach) async {
    final currentUser = state.value;
    if (currentUser == null) return;

    final updatedUser = currentUser.copyWith(armReach: armReach);
    await ref.read(userInfoUpdateUsecaseProvider).execute(armReach, 'armReach');
    state = AsyncData(updatedUser);
  }
  
  Future<void>updateUserProfileImage(String profileImageUrl) async {
    final currentUser = state.value;
    if (currentUser == null) return;

    final updatedUser = currentUser.copyWith(profileImageUrl: profileImageUrl);
    await ref.read(userInfoUpdateUsecaseProvider).execute(profileImageUrl, 'profileImageUrl');
    state = AsyncData(updatedUser);
  }

  Future<void> removeFavoriteGym(String gymName) async {
    final currentUser = state.value;
    if (currentUser == null) return;

    final updatedFavoriteGyms = [...?currentUser.favoriteGyms]..remove(gymName);
    final updatedUser = currentUser.copyWith(favoriteGyms: updatedFavoriteGyms);
    await ref
        .read(userInfoUpdateUsecaseProvider)
        .execute(updatedFavoriteGyms, 'favoriteGyms');
    state = AsyncData(updatedUser);
  }
}

final userProvider = AsyncNotifierProvider<_UserNotifier, User>(
  _UserNotifier.new,
);
