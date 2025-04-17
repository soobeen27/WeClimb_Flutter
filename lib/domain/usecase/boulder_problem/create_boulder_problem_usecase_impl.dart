import 'package:weclimb_revive/domain/entity/boulder_problem.dart';
import 'package:weclimb_revive/domain/repository/boulder_problem/boulder_problem_create_repository.dart';
import 'package:weclimb_revive/domain/usecase/boulder_problem/create_boulder_problem_usecase.dart';

class CreateBoulderProblemUsecaseImpl implements CreateBoulderProblemUsecase {
  final BoulderProblemCreateRepository _repository;

  CreateBoulderProblemUsecaseImpl(this._repository);

  @override
  Future<void> execute(String userUID, BoulderProblem problem) async {
    await _repository.createBoulderProblem(userUID, problem);
  }
}
