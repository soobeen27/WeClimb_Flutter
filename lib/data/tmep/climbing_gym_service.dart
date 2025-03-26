import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:weclimbRevive/domain/entity/climbing_gym.dart';

class ClimbingGymService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<ClimbingGym>> fetchClimbingGyms() async {
    try {
      // Firestore 연결 확인
      if (_firestore == null) {
        throw Exception('Firestore가 초기화되지 않았습니다.');
      }

      // 데이터 가져오기 시도
      final collection = _firestore.collection('ClimbingGyms');
      final snapshot = await collection.get().timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw TimeoutException('데이터 가져오기 시간 초과');
        },
      );
      
      if (snapshot.docs.isEmpty) {
        return [];
      }

      final gyms = snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        try {
          return ClimbingGym.fromJson({
            'id': doc.id,
            ...data,
          });
        } catch (e) {
          rethrow;
        }
      }).toList();

      return gyms;
    } catch (e, stack) {
      rethrow;
    }
  }

  Stream<List<ClimbingGym>> streamClimbingGyms() {
    return _firestore.collection('ClimbingGyms').snapshots().map(
      (snapshot) {
        return snapshot.docs.map(
          (doc) {
            try {
              return ClimbingGym.fromJson({
                'id': doc.id,
                ...doc.data() as Map<String, dynamic>,
              });
            } catch (e) {
              rethrow;
            }
          },
        ).toList();
      },
    );
  }

  // 단일 암장 정보 가져오기
  Future<ClimbingGym?> fetchGymById(String gymId) async {
    try {
      final docSnapshot = await _firestore
          .collection('ClimbingGyms')
          .doc(gymId)
          .get()
          .timeout(
            const Duration(seconds: 5),
            onTimeout: () {
              throw TimeoutException('데이터 가져오기 시간 초과');
            },
          );
      
      if (!docSnapshot.exists) {
        return null;
      }

      final data = docSnapshot.data() as Map<String, dynamic>;
      
      try {
        final gym = ClimbingGym.fromJson({
          'id': docSnapshot.id,
          ...data,
        });
        return gym;
      } catch (e) {
        rethrow;
      }
    } catch (e) {
      rethrow;
    }
  }
} 