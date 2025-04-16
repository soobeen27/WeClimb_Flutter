import 'package:weclimb_revive/core/dicontainer/dicontainer.dart';
import 'package:weclimb_revive/domain/entity/user.dart';
import 'package:weclimb_revive/domain/entity/boulder_problem.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class _UserNotifier extends AsyncNotifier<User> {
  @override
  Future<User> build() async {
    return _fetchUser();
  }

  Future<void> setHomeGym(String gymName) async {
    final currentUser = state.value;
    if (currentUser == null) return;

    final updatedUser = currentUser.copyWith(homeGym: gymName);

    // 파이어베이스에 업데이트
    state = AsyncData(updatedUser);
  }

  Future<void> addFavoriteGym(String gymName) async {
    final currentUser = state.value;
    if (currentUser == null) return;

    final updatedFavoriteGyms = currentUser.favoriteGyms ?? [];

    updatedFavoriteGyms.add(gymName);

    final updatedUser = currentUser.copyWith(favoriteGyms: updatedFavoriteGyms);
    // 파이어베이스에 업데이트

    state = AsyncData(updatedUser);
  }

  Future<void> removeFavoriteGym(String gymName) async {
    final currentUser = state.value;
    if (currentUser == null) return;

    final updatedFavoriteGyms = currentUser.favoriteGyms ?? [];

    updatedFavoriteGyms.remove(gymName);

    final updatedUser = currentUser.copyWith(favoriteGyms: updatedFavoriteGyms);

    // 파이어베이스에 업데이트

    state = AsyncData(updatedUser);
  }

  Future<User> _fetchUser() async {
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
      recordedProblems: [
        BoulderProblem(
          uid: 'bp001',
          gymName: '더클라임 B 홍대점',
          grade: '빨',
          hold: '하양',
          tryTimes: 3,
          finish: true,
          satisfaction: 4,
          date: DateTime(2025, 4, 1, 14, 30),
        ),
        BoulderProblem(
          uid: 'bp001',
          gymName: '더클라임 B 홍대점',
          grade: '빨',
          hold: '주황',
          tryTimes: 3,
          finish: true,
          satisfaction: 4,
          date: DateTime(2025, 4, 2, 14, 30),
        ),
        BoulderProblem(
          uid: 'bp001',
          gymName: '더클라임 B 홍대점',
          grade: '빨',
          hold: '노랑',
          tryTimes: 3,
          finish: false,
          satisfaction: 4,
          date: DateTime(2025, 4, 1, 14, 30),
        ),
        BoulderProblem(
          uid: 'bp001',
          gymName: '더클라임 B 홍대점',
          grade: '흰',
          hold: '초록',
          tryTimes: 3,
          finish: true,
          satisfaction: 4,
          date: DateTime(2025, 4, 1, 14, 30),
        ),
        BoulderProblem(
          uid: 'bp001',
          gymName: '더클라임 B 홍대점',
          grade: '흰',
          hold: '민트',
          tryTimes: 3,
          finish: true,
          satisfaction: 4,
          date: DateTime(2025, 4, 1, 14, 30),
        ),
        BoulderProblem(
          uid: 'bp002',
          gymName: '더클라임 B 홍대점',
          grade: '흰',
          hold: '핑크',
          tryTimes: 5,
          finish: false,
          satisfaction: null,
          date: DateTime(2025, 3, 2, 19, 10),
        ),
        BoulderProblem(
          uid: 'bp002',
          gymName: '더클라임 B 홍대점',
          grade: '빨',
          hold: '핑크',
          tryTimes: 5,
          finish: false,
          satisfaction: null,
          date: DateTime(2025, 3, 2, 19, 10),
        ),
        BoulderProblem(
          uid: 'bp003',
          gymName: '락스타클라이밍',
          grade: '빨',
          hold: '민트',
          tryTimes: 1,
          finish: true,
          satisfaction: 5,
          date: DateTime(2025, 4, 1, 10, 0),
        ),
        BoulderProblem(
          uid: 'bp004',
          gymName: '더클라임 B 홍대점',
          grade: '흰',
          hold: '핑크',
          tryTimes: 2,
          finish: false,
          satisfaction: null,
          date: DateTime(2025, 3, 3, 15, 45),
        ),
        BoulderProblem(
          uid: 'bp005',
          gymName: '락스타클라이밍',
          grade: '빨',
          hold: '민트',
          tryTimes: 6,
          finish: true,
          satisfaction: 3,
          date: DateTime(2025, 3, 4, 18, 0),
        ),
      ],
    );
  }
}

final userProvider = AsyncNotifierProvider<_UserNotifier, User>(
  _UserNotifier.new,
);
