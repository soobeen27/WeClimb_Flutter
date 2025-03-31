import 'package:weclimb_revive/domain/entity/climbing_gym.dart';
import 'package:weclimb_revive/domain/repository/gym/gym_repository.dart';

abstract class GymUsecase {
  Future<List<ClimbingGym>> excute();
}

class GymUsecaseImpl implements GymUsecase {
  final GymRepository _gymRepository;

  GymUsecaseImpl(this._gymRepository);

  @override
  Future<List<ClimbingGym>> excute() async {
    return _gymRepository.fetchGyms();
  }
}
