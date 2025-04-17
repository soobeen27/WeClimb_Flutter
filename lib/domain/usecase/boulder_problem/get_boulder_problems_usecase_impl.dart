import 'package:weclimb_revive/domain/entity/boulder_problem.dart';
import 'package:weclimb_revive/domain/repository/boulder_problem/boulder_problem_read_repository.dart';
import 'package:weclimb_revive/domain/usecase/boulder_problem/get_boulder_problems_usecase.dart';

class GetBoulderProblemsUsecaseImpl implements GetBoulderProblemsUsecase {
  final BoulderProblemReadRepository _repository;

  GetBoulderProblemsUsecaseImpl(this._repository);

  @override
  Future<List<BoulderProblem>> execute(String userUID) async {
    return await _repository.getBoulderProblems(userUID);
  }
}
