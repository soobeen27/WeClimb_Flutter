import 'package:weclimb_revive/domain/entity/boulder_problem.dart';

abstract class GetBoulderProblemsUsecase {
  Future<List<BoulderProblem>> execute(String userUID);
}
