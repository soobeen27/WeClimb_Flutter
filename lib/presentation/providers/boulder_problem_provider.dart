import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weclimb_revive/domain/entity/boulder_problem.dart';

class _BoulderProblemNotifier extends AsyncNotifier<List<BoulderProblem>> {
  @override
  Future<List<BoulderProblem>> build() async {
    return [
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
    ];
  }
}

final boulderProblemProvider =
    AsyncNotifierProvider<_BoulderProblemNotifier, List<BoulderProblem>>(
      _BoulderProblemNotifier.new,
    );
