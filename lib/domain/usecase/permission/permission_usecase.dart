import 'package:weclimb_revive/domain/repository/permission/permission_repository.dart';

abstract class PermissionUsecase {
  /// 앱 권한 요청
  Future<bool> requestPermissions();
}

class PermissionUsecaseImpl implements PermissionUsecase {
  final PermissionRepository _permissionRepository;

  PermissionUsecaseImpl(this._permissionRepository);

  @override
  Future<bool> requestPermissions() {
    return _permissionRepository.requestPermissions();
  }
} 