import 'dart:io';
import 'package:weclimb_revive/domain/entity/user.dart';

abstract class UserUpdateRepository {
  Future<void> updateUser<T>(T data, String field);
  Future<String> uploadProfileImageToStorage(File imageFile);
}