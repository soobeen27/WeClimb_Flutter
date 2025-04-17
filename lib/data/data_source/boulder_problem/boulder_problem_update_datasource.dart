import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:weclimb_revive/data/dto/boulder_problem_dto.dart';
import 'package:weclimb_revive/domain/entity/boulder_problem.dart';

abstract class BoulderProblemUpdateDataSource {
  Future<void> updateBoulderProblem(String userUID, BoulderProblem problem);
}

class BoulderProblemUpdateDataSourceImpl
    implements BoulderProblemUpdateDataSource {
  final FirebaseFirestore _firestore;

  BoulderProblemUpdateDataSourceImpl(this._firestore);

  @override
  Future<void> updateBoulderProblem(
    String userUID,
    BoulderProblem problem,
  ) async {
    final problemDto = BoulderProblemDTO.toFirestore(problem);
    await _firestore
        .collection('users')
        .doc(userUID)
        .collection('boulderProblems')
        .doc(problem.uid)
        .update(problemDto);
  }
}
