import 'package:weclimb_revive/data/data_source/boulder_problem/boulder_problem_read_datasource.dart';
import 'package:weclimb_revive/domain/entity/boulder_problem.dart';
import 'package:weclimb_revive/domain/repository/boulder_problem/boulder_problem_read_repository.dart';

class BoulderProblemReadRepositoryImpl implements BoulderProblemReadRepository {
  final BoulderProblemReadDataSource _dataSource;

  BoulderProblemReadRepositoryImpl(this._dataSource);

  @override
  Future<List<BoulderProblem>> getBoulderProblems(String userUID) async {
    return await _dataSource.getBoulderProblems(userUID);
  }
}
