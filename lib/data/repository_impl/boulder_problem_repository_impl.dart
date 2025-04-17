import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:weclimb_revive/domain/entity/boulder_problem.dart';
import 'package:weclimb_revive/domain/repository/boulder_problem_repository.dart';
import 'package:weclimb_revive/data/dto/boulder_problem_dto.dart';

class BoulderProblemRepositoryImpl implements BoulderProblemRepository {
  final FirebaseFirestore _firestore;
  
  // 컬렉션 경로
  static const String usersCollection = 'users';
  static const String problemsSubcollection = 'boulderProblems';
  
  BoulderProblemRepositoryImpl({
    required FirebaseFirestore firestore,
  }) : _firestore = firestore;
  
  @override
  Future<void> saveProblem(String userId, BoulderProblem problem) async {
    try {
      // Entity를 DTO를 통해 Firestore 데이터로 변환
      final data = BoulderProblemDTO.toFirestore(problem);
      
      await _firestore
          .collection(usersCollection)
          .doc(userId)
          .collection(problemsSubcollection)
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
          .collection(usersCollection)
          .doc(userId)
          .collection(problemsSubcollection)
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
  Future<void> updateProblem(String userId, BoulderProblem problem) async {
    try {
      // Entity를 DTO를 통해 Firestore 데이터로 변환
      final data = BoulderProblemDTO.toFirestore(problem);
      
      await _firestore
          .collection(usersCollection)
          .doc(userId)
          .collection(problemsSubcollection)
          .doc(problem.uid)
          .update(data);
    } catch (e) {
      throw Exception('Failed to update problem: $e');
    }
  }
  
  @override
  Future<void> deleteProblem(String userId, String problemId) async {
    try {
      await _firestore
          .collection(usersCollection)
          .doc(userId)
          .collection(problemsSubcollection)
          .doc(problemId)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete problem: $e');
    }
  }
  
  @override
  Future<void> markProblemAsComplete(
    String userId, 
    String problemId, 
    int tryTimes,
    int satisfaction,
  ) async {
    try {
      await _firestore
          .collection(usersCollection)
          .doc(userId)
          .collection(problemsSubcollection)
          .doc(problemId)
          .update({
        'finish': true,
        'tryTimes': tryTimes,
        'satisfaction': satisfaction,
      });
    } catch (e) {
      throw Exception('Failed to mark problem as complete: $e');
    }
  }
  
  @override
  Future<void> markProblemAsPassed(String userId, String problemId, int tryTimes) async {
    try {
      await _firestore
          .collection(usersCollection)
          .doc(userId)
          .collection(problemsSubcollection)
          .doc(problemId)
          .update({
            'finish': false,
            'tryTimes': tryTimes
          });
    } catch (e) {
      throw Exception('Failed to mark problem as passed: $e');
    }
  }
} 