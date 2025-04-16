import 'package:weclimb_revive/domain/entity/user.dart';

abstract class UserReadRemoteDataSource {
  Future<User?> userInfoFromUID(String uid);
  Future<User?> userInfoFromName(String name);
  Future<User?> myInfo();
  Future<String> myUID();
}