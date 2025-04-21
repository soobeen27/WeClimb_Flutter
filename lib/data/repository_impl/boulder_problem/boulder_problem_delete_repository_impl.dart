import 'package:weclimb_revive/data/data_source/boulder_problem/boulder_problem_delete_datasource.dart';
import 'package:weclimb_revive/domain/repository/boulder_problem/boulder_problem_delete_repository.dart';

class BoulderProblemDeleteRepositoryImpl
    implements BoulderProblemDeleteRepository {
  final BoulderProblemDeleteDataSource _dataSource;

  BoulderProblemDeleteRepositoryImpl(this._dataSource);

  @override
  Future<void> deleteBoulderProblem(String uid) async {
    await _dataSource.deleteBoulderProblem(uid);
  }
}
