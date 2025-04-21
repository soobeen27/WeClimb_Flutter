import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

abstract class BoulderProblemDeleteDataSource {
  Future<void> deleteBoulderProblem(String uid);
}

class BoulderProblemDeleteDataSourceImpl
    implements BoulderProblemDeleteDataSource {
  @override
  Future<void> deleteBoulderProblem(String uid) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception('User not found');
    }
    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('boulderProblems')
        .doc(uid)
        .delete();
  }
}
