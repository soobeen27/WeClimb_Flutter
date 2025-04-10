import 'package:weclimb_revive/data/dto/user_dto.dart';

abstract class UserInfoRemoteDataSource {
  Future<void> saveUserInfo(UserDTO user);
  Future<UserDTO?> getUserInfo(String uid);

  Future<void> updateMarketingAgreement({
    required String uid,
    required bool agreement,
  });
}
