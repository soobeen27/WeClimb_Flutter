import 'package:weclimb_revive/domain/repository/user/user_info_remote_repository.dart';
import 'package:weclimb_revive/domain/entity/user.dart';

abstract class SaveUserInfoUsecase {
  Future<void> call(User user);
}

class SaveUserInfoUsecaseImpl implements SaveUserInfoUsecase {
  final UserInfoRemoteRepository _userInfoRemoteRepository;

  SaveUserInfoUsecaseImpl(this._userInfoRemoteRepository);

  @override
  Future<void> call(User user) async {
    await _userInfoRemoteRepository.saveUserInfo(user);
  }
}