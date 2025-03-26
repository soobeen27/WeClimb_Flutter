import 'package:weclimbRevive/domain/entity/climbing_gym.dart';

abstract class GymRepository {
  Future<List<ClimbingGym>> fetchGyms();
}
