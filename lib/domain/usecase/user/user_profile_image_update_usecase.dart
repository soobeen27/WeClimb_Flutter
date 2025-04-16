import 'dart:io';
import 'package:weclimb_revive/domain/entity/user.dart';
import 'package:weclimb_revive/domain/repository/user/user_read_repository.dart';
import 'package:weclimb_revive/domain/repository/user/user_update_repository.dart';

abstract class UserProfileImageUpdateUsecase {
  Future<String> execute(File imageFile);
}

class UserProfileImageUpdateUsecaseImpl implements UserProfileImageUpdateUsecase {
  final UserUpdateRepository _repository;

  UserProfileImageUpdateUsecaseImpl(this._repository);

  @override
  Future<String> execute(File imageFile) {
    return _repository.uploadProfileImageToStorage(imageFile);
  }
}