import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:weclimb_revive/domain/entity/user.dart';
import 'package:weclimb_revive/data/dto/user_dto.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:weclimb_revive/data/data_source/user/user_read_datasource.dart';

class UserReadRemoteDataSourceImpl implements UserReadRemoteDataSource {
  final FirebaseFirestore _firestore;

  UserReadRemoteDataSourceImpl(this._firestore);

  @override
  Future<User?> userInfoFromUID(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    return UserDTO.fromFirestore(doc.data()!).toEntity();
  }

  @override
  Future<User?> userInfoFromName(String name) async {
    final snapshot = await _firestore
        .collection('users')
        .where('userName', isEqualTo: name)
        .get();
    if (snapshot.docs.isEmpty) return null;
    return UserDTO.fromFirestore(snapshot.docs.first.data()).toEntity();
  }

  @override
  Future<User?> myInfo() async {
    final uid = await myUID();
    return userInfoFromUID(uid);
  }

  @override
  Future<String> myUID() async {
    final user = fb_auth.FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception("User not logged in");
    return user.uid;
  }
}