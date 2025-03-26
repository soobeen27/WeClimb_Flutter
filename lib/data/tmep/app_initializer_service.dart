import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:weclimbRevive/firebase_options.dart';

class AppInitializerService {
  static Future<void> initialize() async {
    try {
      // Firebase 초기화
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      
      // Firestore 연결 테스트
      final firestore = FirebaseFirestore.instance;
      await firestore.collection('ClimbingGyms').limit(1).get();
    } catch (e) {
      // Firebase 초기화 실패해도 앱은 계속 실행
    }
  }
} 