import 'package:weclimb_revive/domain/entity/climbing_gym.dart';

abstract class GymRepository {
  Future<List<ClimbingGym>> fetchGyms();
}
