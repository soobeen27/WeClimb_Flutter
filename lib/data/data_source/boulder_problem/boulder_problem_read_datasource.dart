import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:weclimb_revive/data/dto/boulder_problem_dto.dart';
import 'package:weclimb_revive/domain/entity/boulder_problem.dart';

abstract class BoulderProblemReadDataSource {
  Future<List<BoulderProblem>> getBoulderProblems(String userUID);
}

class BoulderProblemReadDataSourceImpl implements BoulderProblemReadDataSource {
  final FirebaseFirestore _firestore;

  BoulderProblemReadDataSourceImpl(this._firestore);

  @override
  Future<List<BoulderProblem>> getBoulderProblems(String userUID) async {
    final doc =
        await _firestore
            .collection('users')
            .doc(userUID)
            .collection('boulderProblems')
            .get();
    return doc.docs
        .map((e) => BoulderProblemDTO.fromFirestore(e.data()))
        .toList();
  }
}
