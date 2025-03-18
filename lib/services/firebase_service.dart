import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:weclimbRevive/models/boulder_problem.dart';
import 'package:weclimbRevive/models/attempt.dart';
import 'package:weclimbRevive/models/climbing_session.dart';

class FirebaseService {
  // Firebase 인스턴스
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // 사용자 로그인 상태 확인
  bool get isUserLoggedIn => _auth.currentUser != null;
  String? get userId => _auth.currentUser?.uid;

  // Firebase 초기화
  static Future<void> initialize() async {
    await Firebase.initializeApp();
  }

  // 익명 로그인
  Future<User?> signInAnonymously() async {
    try {
      final userCredential = await _auth.signInAnonymously();
      return userCredential.user;
    } catch (e) {
      print('익명 로그인 실패: $e');
      return null;
    }
  }

  // 이메일 회원가입
  Future<User?> signUpWithEmail(String email, String password) async {
    try {
      final userCredential = await _auth
          .createUserWithEmailAndPassword(
            email: email,
            password: password,
          );
      return userCredential.user;
    } catch (e) {
      print('이메일 회원가입 실패: $e');
      return null;
    }
  }

  // 이메일 로그인
  Future<User?> signInWithEmail(String email, String password) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential.user;
    } catch (e) {
      print('이메일 로그인 실패: $e');
      return null;
    }
  }

  // 로그아웃
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      print('로그아웃 실패: $e');
    }
  }

  // 사용자 프로필 저장
  Future<bool> saveUserProfile(Map<String, dynamic> userData) async {
    if (!isUserLoggedIn) return false;

    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .set(userData, SetOptions(merge: true));
      return true;
    } catch (e) {
      print('사용자 프로필 저장 실패: $e');
      return false;
    }
  }

  // 사용자 프로필 가져오기
  Future<Map<String, dynamic>?> getUserProfile() async {
    if (!isUserLoggedIn) return null;

    try {
      final doc =
          await _firestore.collection('users').doc(userId).get();
      return doc.data();
    } catch (e) {
      print('사용자 프로필 가져오기 실패: $e');
      return null;
    }
  }

  // 등반 세션 저장
  Future<bool> saveClimbingSession(ClimbingSession session) async {
    if (!isUserLoggedIn) return false;

    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('sessions')
          .add(session.toJson());
      return true;
    } catch (e) {
      print('등반 세션 저장 실패: $e');
      return false;
    }
  }

  // 등반 세션 목록 가져오기
  Future<List<ClimbingSession>> getClimbingSessions() async {
    if (!isUserLoggedIn) return [];

    try {
      final snapshot =
          await _firestore
              .collection('users')
              .doc(userId)
              .collection('sessions')
              .orderBy('date', descending: true)
              .get();

      return snapshot.docs
          .map((doc) => ClimbingSession.fromJson(doc.data()))
          .toList();
    } catch (e) {
      print('등반 세션 가져오기 실패: $e');
      return [];
    }
  }

  // 동영상 업로드
  Future<String?> uploadVideo(
    File videoFile,
    String problemId,
  ) async {
    if (!isUserLoggedIn) return null;

    try {
      final filename = '${DateTime.now().millisecondsSinceEpoch}.mp4';
      final ref = _storage
          .ref()
          .child('users')
          .child(userId!)
          .child('videos')
          .child(problemId)
          .child(filename);

      final uploadTask = ref.putFile(videoFile);
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      print('동영상 업로드 실패: $e');
      return null;
    }
  }

  // 볼더링 문제 저장
  Future<bool> saveBoulderProblem(BoulderProblem problem) async {
    if (!isUserLoggedIn) return false;

    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('problems')
          .doc(problem.id)
          .set({
            'id': problem.id,
            'name': problem.name,
            'difficulty': problem.difficulty,
            'holdColor': problem.holdColor,
            'isCompleted': problem.isCompleted,
            'createdAt': problem.createdAt.toIso8601String(),
          });

      // 각 시도도 하위 컬렉션으로 저장
      for (final attempt in problem.attempts) {
        await _firestore
            .collection('users')
            .doc(userId)
            .collection('problems')
            .doc(problem.id)
            .collection('attempts')
            .doc(attempt.id)
            .set({
              'id': attempt.id,
              'videoPath': attempt.videoPath,
              'thumbnailPath': attempt.thumbnailPath,
              'durationSeconds': attempt.durationSeconds,
              'createdAt': attempt.createdAt.toIso8601String(),
            });
      }
      return true;
    } catch (e) {
      print('볼더링 문제 저장 실패: $e');
      return false;
    }
  }

  // 볼더링 문제 가져오기
  Future<List<BoulderProblem>> getBoulderProblems() async {
    if (!isUserLoggedIn) return [];

    try {
      final problemsSnapshot =
          await _firestore
              .collection('users')
              .doc(userId)
              .collection('problems')
              .get();

      List<BoulderProblem> problems = [];

      for (final doc in problemsSnapshot.docs) {
        final problemData = doc.data();
        final problemId = doc.id;

        // 문제의 시도 정보 가져오기
        final attemptsSnapshot =
            await _firestore
                .collection('users')
                .doc(userId)
                .collection('problems')
                .doc(problemId)
                .collection('attempts')
                .orderBy('createdAt', descending: true)
                .get();

        List<Attempt> attempts =
            attemptsSnapshot.docs.map((attemptDoc) {
              final attemptData = attemptDoc.data();
              return Attempt(
                id: attemptData['id'],
                videoPath: attemptData['videoPath'],
                thumbnailPath: attemptData['thumbnailPath'],
                durationSeconds: attemptData['durationSeconds'],
                createdAt: DateTime.parse(attemptData['createdAt']),
              );
            }).toList();

        problems.add(
          BoulderProblem(
            id: problemData['id'],
            name: problemData['name'],
            difficulty: problemData['difficulty'],
            holdColor: problemData['holdColor'],
            isCompleted: problemData['isCompleted'],
            attempts: attempts,
          ),
        );
      }

      return problems;
    } catch (e) {
      print('볼더링 문제 가져오기 실패: $e');
      return [];
    }
  }
}
