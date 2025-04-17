import 'package:weclimb_revive/domain/entity/boulder_problem.dart';

abstract class BoulderProblemReadRepository {
  Future<List<BoulderProblem>> getBoulderProblems(String userUID);
}
