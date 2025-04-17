import 'package:weclimb_revive/domain/entity/boulder_problem.dart';

abstract class CreateBoulderProblemUsecase {
  Future<void> execute(String userUID, BoulderProblem problem);
}
