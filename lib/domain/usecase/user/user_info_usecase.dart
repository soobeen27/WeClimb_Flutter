import 'package:weclimb_revive/domain/entity/user.dart';
import 'package:weclimb_revive/domain/repository/user/user_read_repository.dart';

abstract class UserInfoUseCase {
  Future<User?> execute();
}

class UserInfoUseCaseImpl implements UserInfoUseCase {
  final UserReadRepository _repository;

  UserInfoUseCaseImpl(this._repository);

  @override
  Future<User?> execute() {
    return _repository.myInfo();
  }
}