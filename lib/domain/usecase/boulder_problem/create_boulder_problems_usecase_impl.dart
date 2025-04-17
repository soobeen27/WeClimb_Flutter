import 'package:weclimb_revive/domain/entity/boulder_problem.dart';
import 'package:weclimb_revive/domain/repository/boulder_problem/boulder_problem_create_repository.dart';
import 'package:weclimb_revive/domain/usecase/boulder_problem/create_boulder_problems_usecase.dart';

class CreateBoulderProblemsUsecaseImpl implements CreateBoulderProblemsUsecase {
  final BoulderProblemCreateRepository _repository;

  CreateBoulderProblemsUsecaseImpl(this._repository);

  @override
  Future<void> execute(String userUID, List<BoulderProblem> problems) async {
    await _repository.createBoulderProblems(userUID, problems);
  }
}
