import 'package:weclimb_revive/data/data_source/permission/permission_datasource.dart';
import 'package:weclimb_revive/domain/repository/permission/permission_repository.dart';

class PermissionRepositoryImpl implements PermissionRepository {
  final PermissionDataSource _permissionDataSource;

  PermissionRepositoryImpl(this._permissionDataSource);

  @override
  Future<bool> requestPermissions() {
    return _permissionDataSource.requestPermissions();
  }
} 