import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:weclimb_revive/data/dto/boulder_problem_dto.dart';
import 'package:weclimb_revive/domain/entity/boulder_problem.dart';

abstract class BoulderProblemUpdateDataSource {
  Future<void> updateBoulderProblems(
    String userUID,
    List<BoulderProblem> problems,
  );
}

class BoulderProblemUpdateDataSourceImpl
    implements BoulderProblemUpdateDataSource {
  final FirebaseFirestore _firestore;

  BoulderProblemUpdateDataSourceImpl(this._firestore);

  @override
  Future<void> updateBoulderProblems(
    String userUID,
    List<BoulderProblem> problems,
  ) async {
    final batch = _firestore.batch();
    for (var problem in problems) {
      final problemDto = BoulderProblemDTO.toFirestore(problem);
      batch.update(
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
