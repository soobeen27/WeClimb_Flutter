import 'package:weclimb_revive/domain/entity/user.dart';

abstract class UserReadDataSource {
  Future<User?> userInfoFromUID(String uid);
  Future<User?> userInfoFromName(String name);
  Future<User?> myInfo();
  Future<String> myUID();
}