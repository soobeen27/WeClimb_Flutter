import 'package:weclimbRevive/data/data_source/permission/permission_datasource.dart';
import 'package:weclimbRevive/domain/repository/permission/permission_repository.dart';

class PermissionRepositoryImpl implements PermissionRepository {
  final PermissionDataSource _permissionDataSource;

  PermissionRepositoryImpl(this._permissionDataSource);

  @override
  Future<bool> requestPermissions() {
    return _permissionDataSource.requestPermissions();
  }
} 