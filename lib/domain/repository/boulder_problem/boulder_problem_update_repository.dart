import 'package:weclimb_revive/domain/entity/boulder_problem.dart';

abstract class BoulderProblemUpdateRepository {
  Future<void> updateBoulderProblems(
    String userUID,
    List<BoulderProblem> problems,
  );
}
