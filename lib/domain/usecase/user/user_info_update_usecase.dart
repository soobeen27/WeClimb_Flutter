import 'package:weclimb_revive/domain/entity/user.dart';
import 'package:weclimb_revive/domain/repository/user/user_update_repository.dart';

abstract class UserInfoUpdateUsecase {
  Future<void> execute<T>(T data, String field);
}

class UserInfoUpdateUsecaseImpl implements UserInfoUpdateUsecase {
  final UserUpdateRepository _repository;

  UserInfoUpdateUsecaseImpl(this._repository);

  @override
  Future<void> execute<T>(T data, String field) {
    print('[Firestore] Updating $field to "$data"');
    return _repository.updateUser(data, field);
  }
}