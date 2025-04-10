import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:weclimb_revive/domain/entity/user.dart';
import 'package:weclimb_revive/data/dto/user_dto.dart';
import 'user_info_remote_datasource.dart';

class UserInfoRemoteDataSourceImpl implements UserInfoRemoteDataSource {
  final FirebaseFirestore _firestore;

  UserInfoRemoteDataSourceImpl(this._firestore);

  @override
  Future<void> saveUserInfo(UserDTO user) async {
    await _firestore.collection('users').doc(user.uid).set(
          user.toFirestore()
        );
  }

  @override
  Future<UserDTO?> getUserInfo(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    return UserDTO.fromFirestore(doc.data() ?? {});
  }

  @override
  Future<void> updateMarketingAgreement({
    required String uid,
    required bool agreement,
  }) async {
    await _firestore.collection('users').doc(uid).update({
      'marketingAggrement': agreement,
      'lastModified': FieldValue.serverTimestamp(),
    });
  }
}
