import 'package:weclimb_revive/data/data_source/user/user_info_remote_datasource.dart';
import 'package:weclimb_revive/domain/entity/user.dart';
import 'package:weclimb_revive/domain/repository/user/user_info_remote_repository.dart';
import 'package:weclimb_revive/data/dto/user_dto.dart';

class UserInfoRemoteRepositoryImpl implements UserInfoRemoteRepository {
  final UserInfoRemoteDataSource remoteDataSource;

  UserInfoRemoteRepositoryImpl({required this.remoteDataSource});
  
  @override
  Future<void> saveUserInfo(User user) async {
    final dto = UserDTO.fromEntity(user);
    await remoteDataSource.saveUserInfo(dto);
  }

  @override
  Future<User> getUserInfo(String uid) async {
    final dto = await remoteDataSource.getUserInfo(uid);
    return dto?.toEntity() ?? (throw Exception('User not found'));
  }
}
