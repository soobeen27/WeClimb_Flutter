import 'package:weclimb_revive/core/dicontainer/dicontainer.dart';
import 'package:weclimb_revive/domain/entity/user.dart';
import 'package:weclimb_revive/domain/entity/boulder_problem.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class _UserNotifier extends AsyncNotifier<User> {
  @override
  Future<User> build() async {
    return User(
      marketingAggrement: false,
      name: '수빈',
      uid: '1234567890',
      userRole: 'user',
      lastModified: DateTime.now(),
      creationDate: DateTime.now(),
      height: 180,
      armReach: 180,
      profileImageUrl:
          'https://firebasestorage.googleapis.com/v0/b/weclimbrevive.firebasestorage.app/o/climbingGymProfileImage%2Fstudioboulder.jpeg?alt=media&token=7efbb88c-af1e-4e66-beb5-591d973f06b1',
      homeGym: '웨이브락 남천',
      recordedProblems: [
        BoulderProblem(
          uid: 'bp001',
          gymName: '더클라임 홍대',
          grade: '빨',
          hold: 'Red',
          tryTimes: 3,
          finish: true,
          satisfaction: 4,
          date: DateTime(2025, 3, 1, 14, 30),
        ),
        BoulderProblem(
          uid: 'bp002',
          gymName: '더클라임 홍대',
          grade: '흰',
          hold: 'Blue',
          tryTimes: 5,
          finish: false,
          satisfaction: null,
          date: DateTime(2025, 3, 2, 19, 10),
        ),
        BoulderProblem(
          uid: 'bp003',
          gymName: '클라이밍파크 성수',
          grade: '빨',
          hold: 'Green',
          tryTimes: 1,
          finish: true,
          satisfaction: 5,
          date: DateTime(2025, 2, 27, 10, 0),
        ),
        BoulderProblem(
          uid: 'bp004',
          gymName: '더클라임 홍대',
          grade: '흰',
          hold: 'Yellow',
          tryTimes: 2,
          finish: false,
          satisfaction: null,
          date: DateTime(2025, 3, 3, 15, 45),
        ),
        BoulderProblem(
          uid: 'bp005',
          gymName: '클라이밍파크 성수',
          grade: '빨',
          hold: 'Purple',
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
