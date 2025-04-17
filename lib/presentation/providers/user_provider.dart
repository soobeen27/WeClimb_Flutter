import 'package:weclimb_revive/core/dicontainer/dicontainer.dart';
import 'package:weclimb_revive/domain/entity/user.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class _UserNotifier extends AsyncNotifier<User> {
  @override
  Future<User> build() async {
    final user = await ref.read(userInfoUsecaseProvider).execute();
    if (user != null) {
      return user;
    } else {
      return User(
        marketingAggrement: false,
        userName: '수빈',
        uid: '1234567890',
        userRole: 'user',
        lastModified: DateTime.now(),
        creationDate: DateTime.now(),
        height: 180,
        armReach: 180,
        favoriteGyms: ['락스타클라이밍', '더클라임 B 홍대점', '서울볼더스 목동', '서울숲클라이밍 종로점'],
        profileImageUrl:
            'https://firebasestorage.googleapis.com/v0/b/weclimbrevive.firebasestorage.app/o/climbingGymProfileImage%2Fstudioboulder.jpeg?alt=media&token=7efbb88c-af1e-4e66-beb5-591d973f06b1',
        homeGym: '웨이브락 남천',
      );
    }
  }

  Future<void> setHomeGym(String gymName) async {
    final currentUser = state.value;
    if (currentUser == null) return;

    final updatedUser = currentUser.copyWith(homeGym: gymName);

    // 파이어베이스에 업데이트
    await ref.read(userInfoUpdateUsecaseProvider).execute(gymName, 'homeGym');
    state = AsyncData(updatedUser);
  }

  Future<void> addFavoriteGym(String gymName) async {
    final currentUser = state.value;
    if (currentUser == null) return;

    final updatedFavoriteGyms = currentUser.favoriteGyms ?? [];

    updatedFavoriteGyms.add(gymName);

    final updatedUser = currentUser.copyWith(favoriteGyms: updatedFavoriteGyms);
    // 파이어베이스에 업데이트
    await ref
        .read(userInfoUpdateUsecaseProvider)
        .execute(updatedFavoriteGyms, 'favoriteGyms');
    state = AsyncData(updatedUser);
  }

  Future<void> removeFavoriteGym(String gymName) async {
    final currentUser = state.value;
    if (currentUser == null) return;

    final updatedFavoriteGyms = currentUser.favoriteGyms ?? [];

    updatedFavoriteGyms.remove(gymName);

    final updatedUser = currentUser.copyWith(favoriteGyms: updatedFavoriteGyms);

    // 파이어베이스에 업데이트
    await ref
        .read(userInfoUpdateUsecaseProvider)
        .execute(updatedFavoriteGyms, 'favoriteGyms');

    state = AsyncData(updatedUser);
  }
}

final userProvider = AsyncNotifierProvider<_UserNotifier, User>(
  _UserNotifier.new,
);
