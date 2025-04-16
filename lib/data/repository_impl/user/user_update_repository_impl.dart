import 'dart:io';
import 'package:weclimb_revive/data/data_source/user/user_update_datasource.dart';
import 'package:weclimb_revive/domain/repository/user/user_update_repository.dart';
import 'package:weclimb_revive/domain/entity/user.dart';

class UserUpdateRepositoryImpl implements UserUpdateRepository {
  final UserUpdateDataSource _userupdatedatasource;

  UserUpdateRepositoryImpl(this._userupdatedatasource);

  @override
  Future<void> updateUser<T>(T data, String field) {
    return _userupdatedatasource.updateUser(data, field);
  }

  @override
  Future<String> uploadProfileImageToStorage(File imageFile) {
    return _userupdatedatasource.uploadProfileImageToStorage(imageFile);
  }
}