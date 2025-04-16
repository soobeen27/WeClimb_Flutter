import 'dart:io';

abstract class UserUpdateDataSource {
  Future<void> updateUser<T>(T data, String field);
  Future<String> uploadProfileImageToStorage(File imageFile);
}
