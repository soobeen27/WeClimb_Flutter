import 'package:weclimb_revive/data/data_source/user/user_read_datasource.dart';
import 'package:weclimb_revive/domain/entity/user.dart';
import 'package:weclimb_revive/domain/repository/user/user_read_repository.dart';

class UserReadRepositoryImpl implements UserReadRepository {
  final UserReadDataSource _userreaddatasource;

  UserReadRepositoryImpl(this._userreaddatasource);

  @override
  Future<User?> myInfo() {
    return _userreaddatasource.myInfo();
  }
}