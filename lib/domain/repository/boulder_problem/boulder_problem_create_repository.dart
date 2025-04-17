import 'package:weclimb_revive/domain/entity/boulder_problem.dart';

abstract class BoulderProblemCreateRepository {
  Future<void> createBoulderProblem(String userUID, BoulderProblem problem);
  Future<void> createBoulderProblems(
    String userUID,
    List<BoulderProblem> problems,
  );
}
