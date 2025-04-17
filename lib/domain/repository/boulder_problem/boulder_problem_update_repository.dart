import 'package:weclimb_revive/domain/entity/boulder_problem.dart';

abstract class BoulderProblemUpdateRepository {
  Future<void> updateBoulderProblem(String userUID, BoulderProblem problem);
}
