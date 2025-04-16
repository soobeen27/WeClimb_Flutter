import 'package:weclimb_revive/domain/entity/user.dart';

abstract class UserReadRepository {
  Future<User?> myInfo();
}
