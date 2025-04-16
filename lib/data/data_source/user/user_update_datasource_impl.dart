import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:weclimb_revive/data/data_source/user/user_update_datasource.dart';

class UserUpdateDataSourceImpl implements UserUpdateDataSource {
  final FirebaseFirestore firestore;
  final FirebaseStorage storage;
  final FirebaseAuth auth;

  UserUpdateDataSourceImpl({
    required this.firestore,
    required this.storage,
    required this.auth,
  });

  @override
  Future<void> updateUser<T>(T data, String field) async {
    final uid = auth.currentUser?.uid;
    if (uid == null) throw Exception("User not logged in");

    final docRef = firestore.collection('users').doc(uid);
    await docRef.update({field: data});
  }

  @override
  Future<String> uploadProfileImageToStorage(File imageFile) async {
    final uid = auth.currentUser?.uid;
    if (uid == null) throw Exception("User not logged in");

    final ref = storage.ref().child('users/$uid/profileImage.jpg');
    await ref.putFile(imageFile);
    return await ref.getDownloadURL();
  }
}
