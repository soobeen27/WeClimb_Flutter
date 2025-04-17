import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:weclimb_revive/data/dto/boulder_problem_dto.dart';
import 'package:weclimb_revive/domain/entity/boulder_problem.dart';

abstract class BoulderProblemCreateDataSource {
  Future<void> createBoulderProblem(String userUID, BoulderProblem problem);
  Future<void> createBoulderProblems(
    String userUID,
    List<BoulderProblem> problems,
  );
}

class BoulderProblemCreateDataSourceImpl
    implements BoulderProblemCreateDataSource {
  final FirebaseFirestore _firestore;

  BoulderProblemCreateDataSourceImpl(this._firestore);

  @override
  Future<void> createBoulderProblem(
    String userUID,
    BoulderProblem problem,
  ) async {
    final problemDto = BoulderProblemDTO.toFirestore(problem);
    await _firestore
        .collection('users')
        .doc(userUID)
        .collection('boulderProblems')
        .doc(problem.uid)
        .set(problemDto);
  }

  @override
  Future<void> createBoulderProblems(
    String userUID,
    List<BoulderProblem> problems,
  ) async {
    final batch = _firestore.batch();
    for (var problem in problems) {
      final problemDto = BoulderProblemDTO.toFirestore(problem);
      batch.set(
        _firestore
            .collection('users')
            .doc(userUID)
            .collection('boulderProblems')
            .doc(problem.uid),
        problemDto,
      );
    }
    await batch.commit();
  }
}
