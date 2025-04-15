import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:weclimb_revive/data/data_source/user/user_delete_datasource.dart';

class UserDeleteRemoteDataSourceImpl implements UserDeleteRemoteDataSource {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  UserDeleteRemoteDataSourceImpl({
    required FirebaseAuth auth,
    required FirebaseFirestore firestore,
  })  : _auth = auth,
        _firestore = firestore;

  @override
  Future<void> deleteUser() async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User is not authenticated');
    }

    try {
      await user.delete();
      print('Authentication 계정 삭제 성공');
    } catch (e) {
      throw Exception('Firebase Auth 삭제 실패: $e');
    }

    try {
      await _firestore.collection('users').doc(user.uid).delete();
      print('Firestore 사용자 문서 삭제 성공');
    } catch (e) {
      throw Exception('Firestore 삭제 실패: $e');
    }
  }
}