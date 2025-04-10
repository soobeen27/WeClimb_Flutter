import 'package:weclimb_revive/domain/entity/user.dart';
import 'package:weclimb_revive/domain/repository/user/user_info_remote_repository.dart';

abstract class SaveUserInfoUsecase {
  Future<void> call(User user);
}

class SaveUserInfoUsecaseImpl implements SaveUserInfoUsecase {
  final UserInfoRemoteRepository _repository;

  SaveUserInfoUsecaseImpl(this._repository);

  @override
  Future<void> call(User user) async {
    await _repository.saveUserInfo(user);
  }
}