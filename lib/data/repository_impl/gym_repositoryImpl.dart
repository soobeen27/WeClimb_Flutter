import 'package:weclimbRevive/data/data_source/gym_datasource.dart';
import 'package:weclimbRevive/domain/entity/climbing_gym.dart';
import 'package:weclimbRevive/domain/repository/gym_repository.dart';

class GymRepositoryImpl implements GymRepository {
  final GymDataSource _gymDataSource;

  GymRepositoryImpl(this._gymDataSource);

  @override
  Future<List<ClimbingGym>> fetchGyms() async {
    return _gymDataSource.fetchGyms();
  }
}
