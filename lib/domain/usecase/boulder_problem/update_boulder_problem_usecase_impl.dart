import 'package:weclimb_revive/domain/entity/boulder_problem.dart';
import 'package:weclimb_revive/domain/repository/boulder_problem/boulder_problem_update_repository.dart';
import 'package:weclimb_revive/domain/usecase/boulder_problem/update_boulder_problem_usecase.dart';

class UpdateBoulderProblemUsecaseImpl implements UpdateBoulderProblemUsecase {
  final BoulderProblemUpdateRepository _repository;

  UpdateBoulderProblemUsecaseImpl(this._repository);

  @override
  Future<void> execute(String userUID, List<BoulderProblem> problems) async {
    await _repository.updateBoulderProblems(userUID, problems);
  }
}
