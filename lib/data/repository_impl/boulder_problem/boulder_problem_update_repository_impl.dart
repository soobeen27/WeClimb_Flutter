import 'package:weclimb_revive/data/data_source/boulder_problem/boulder_problem_update_datasource.dart';
import 'package:weclimb_revive/domain/entity/boulder_problem.dart';
import 'package:weclimb_revive/domain/repository/boulder_problem/boulder_problem_update_repository.dart';

class BoulderProblemUpdateRepositoryImpl
    implements BoulderProblemUpdateRepository {
  final BoulderProblemUpdateDataSource _dataSource;

  BoulderProblemUpdateRepositoryImpl(this._dataSource);

  @override
  Future<void> updateBoulderProblems(
    String userUID,
    List<BoulderProblem> problems,
  ) async {
    await _dataSource.updateBoulderProblems(userUID, problems);
  }
}
