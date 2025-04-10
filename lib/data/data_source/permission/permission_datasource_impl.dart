import 'package:photo_manager/photo_manager.dart';
import 'package:weclimb_revive/data/data_source/permission/permission_datasource.dart';

class PermissionDataSourceImpl implements PermissionDataSource {
  @override
  Future<bool> requestPermissions() async {
    // 갤러리 권한 요청 (읽기, 쓰기, 삭제 권한 포함)
    final result = await PhotoManager.requestPermissionExtend();
    await PhotoManager.setIgnorePermissionCheck(true);

    return result.isAuth;
  }
} 