import 'package:weclimb_revive/domain/entity/user.dart';

abstract class UserInfoRemoteRepository {
  Future<void> saveUserInfo(User user);
  Future<User?> getUserInfo(String uid);

  Future<void> updateMarketingAgreement({
    required String uid,
    required bool agreement,
  });
}