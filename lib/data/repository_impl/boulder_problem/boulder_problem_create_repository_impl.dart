import 'package:weclimb_revive/data/data_source/boulder_problem/boulder_problem_create_datasource.dart';
import 'package:weclimb_revive/domain/entity/boulder_problem.dart';
import 'package:weclimb_revive/domain/repository/boulder_problem/boulder_problem_create_repository.dart';

class BoulderProblemCreateRepositoryImpl
    implements BoulderProblemCreateRepository {
  final BoulderProblemCreateDataSource _dataSource;

  BoulderProblemCreateRepositoryImpl(this._dataSource);

  @override
  Future<void> createBoulderProblem(
    String userUID,
    BoulderProblem problem,
  ) async {
    await _dataSource.createBoulderProblem(userUID, problem);
  }

  @override
  Future<void> createBoulderProblems(
    String userUID,
    List<BoulderProblem> problems,
  ) async {
    await _dataSource.createBoulderProblems(userUID, problems);
  }
}
