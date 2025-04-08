import 'package:weclimb_revive/domain/entity/user.dart';
import 'package:weclimb_revive/domain/repository/user/user_info_remote_repository.dart';

class SaveUserInfoUsecase {
  final UserInfoRemoteRepository _repository;

  SaveUserInfoUsecase(this._repository);

  Future<void> call(User user) async {
    await _repository.saveUserInfo(user);
  }
} 