import 'package:weclimb_revive/domain/entity/boulder_problem.dart';

abstract class BoulderProblemDeleteRepository {
  Future<void> deleteBoulderProblem(String uid);
}
