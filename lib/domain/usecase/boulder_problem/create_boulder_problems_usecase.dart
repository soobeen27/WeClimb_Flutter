import 'package:weclimb_revive/domain/entity/boulder_problem.dart';

abstract class CreateBoulderProblemsUsecase {
  Future<void> execute(String userUID, List<BoulderProblem> problems);
}
