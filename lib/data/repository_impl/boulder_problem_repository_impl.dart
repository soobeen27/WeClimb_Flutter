import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:weclimb_revive/domain/entity/boulder_problem.dart';
import 'package:weclimb_revive/domain/repository/boulder_problem_repository.dart';
import 'package:weclimb_revive/data/dto/boulder_problem_dto.dart';

class BoulderProblemRepositoryImpl implements BoulderProblemRepository {
  final FirebaseFirestore _firestore;
  
  // 컬렉션 경로
  static const String collectionPath = 'climbRecords';
  
  BoulderProblemRepositoryImpl({
    required FirebaseFirestore firestore,
  }) : _firestore = firestore;
  
  @override
  Future<void> saveProblem(BoulderProblem problem) async {
    try {
      // Entity를 DTO를 통해 Firestore 데이터로 변환
      final data = BoulderProblemDTO.toFirestore(problem);
      
      await _firestore
          .collection(collectionPath)
          .doc(problem.uid)
          .set(data);
    } catch (e) {
      throw Exception('Failed to save problem: $e');
    }
  }
  
  @override
  Future<List<BoulderProblem>> getProblemsByUser(String userId) async {
    try {
      final snapshot = await _firestore
          .collection(collectionPath)
          .where('userId', isEqualTo: userId)
          .orderBy('date', descending: true)
          .get();
      
      // Firestore 데이터를 DTO를 통해 Entity로 변환
      return snapshot.docs
          .map((doc) => BoulderProblemDTO.fromFirestore(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to get problems: $e');
    }
  }
  
  @override
  Future<void> updateProblem(BoulderProblem problem) async {
    try {
      // Entity를 DTO를 통해 Firestore 데이터로 변환
      final data = BoulderProblemDTO.toFirestore(problem);
      
      await _firestore
          .collection(collectionPath)
          .doc(problem.uid)
          .update(data);
    } catch (e) {
      throw Exception('Failed to update problem: $e');
    }
  }
  
  @override
  Future<void> deleteProblem(String problemId) async {
    try {
      await _firestore
          .collection(collectionPath)
          .doc(problemId)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete problem: $e');
    }
  }
} 