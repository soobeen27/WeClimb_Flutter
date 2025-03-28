import 'package:weclimbRevive/core/dicontainer/dicontainer.dart';
import 'package:weclimbRevive/domain/entity/user.dart';
import 'package:weclimbRevive/domain/entity/boulder_problem.dart';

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
          id: 'bp1',
          name: '달의 뒷면',
          difficulty: 'V3',
          holdColor: 'Red',
          isCompleted: true,
          satisfaction: 4,
        ),
        BoulderProblem(
          id: 'bp2',
          name: '파도 위를 걷는 자',
          difficulty: 'V5',
          holdColor: 'Blue',
          isCompleted: false,
          satisfaction: null,
        ),
        BoulderProblem(
          id: 'bp3',
          name: '달팽이의 속도',
          difficulty: 'V1',
          holdColor: 'Green',
          isCompleted: true,
          satisfaction: 5,
        ),
        BoulderProblem(
          id: 'bp4',
          name: '중력 저항',
          difficulty: 'V4',
          holdColor: 'Yellow',
          isCompleted: false,
          satisfaction: null,
        ),
        BoulderProblem(
          id: 'bp5',
          name: '은하수를 타고',
          difficulty: 'V6',
          holdColor: 'Purple',
          isCompleted: true,
          satisfaction: 3,
        ),
      ],
    );
  }
}

final userProvider = AsyncNotifierProvider<_UserNotifier, User>(
  _UserNotifier.new,
);
