// import 'dart:async';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:weclimbRevive/domain/entities/climbing_gym.dart';

// class ClimbingGymService {
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;

//   Future<List<ClimbingGym>> fetchClimbingGyms() async {
//     try {
//       print('암장 데이터 가져오기 시작');
      
//       // Firestore 연결 확인
//       if (_firestore == null) {
//         throw Exception('Firestore가 초기화되지 않았습니다.');
//       }

//       // 데이터 가져오기 시도
//       print('Firestore에서 데이터 가져오기 시도...');
//       final collection = _firestore.collection('ClimbingGyms');
//       final snapshot = await collection.get().timeout(
//         const Duration(seconds: 10),
//         onTimeout: () {
//           throw TimeoutException('데이터 가져오기 시간 초과');
//         },
//       );
      
//       print('가져온 문서 수: ${snapshot.docs.length}');
      
//       if (snapshot.docs.isEmpty) {
//         print('가져온 문서가 없습니다.');
//         return [];
//       }

//       final gyms = snapshot.docs.map((doc) {
//         final data = doc.data() as Map<String, dynamic>;
//         print('문서 데이터 변환 중: ${doc.id}');
//         try {
//           return ClimbingGym.fromJson({
//             'id': doc.id,
//             ...data,
//           });
//         } catch (e) {
//           print('문서 변환 실패 - ${doc.id}: $e');
//           rethrow;
//         }
//       }).toList();

//       print('데이터 가져오기 완료: ${gyms.length}개의 암장');
//       return gyms;
//     } catch (e, stack) {
//       print('암장 데이터 가져오기 실패:');
//       print('에러: $e');
//       print('스택 트레이스: $stack');
//       rethrow;
//     }
//   }

//   Stream<List<ClimbingGym>> streamClimbingGyms() {
//     return _firestore.collection('ClimbingGyms').snapshots().map(
//       (snapshot) {
//         print('스트림 데이터 수신: ${snapshot.docs.length}개의 문서');
//         return snapshot.docs.map(
//           (doc) {
//             try {
//               return ClimbingGym.fromJson({
//                 'id': doc.id,
//                 ...doc.data() as Map<String, dynamic>,
//               });
//             } catch (e) {
//               print('스트림 문서 변환 실패 - ${doc.id}: $e');
//               rethrow;
//             }
//           },
//         ).toList();
//       },
//     );
//   }

//   // 단일 암장 정보 가져오기
//   Future<ClimbingGym?> fetchGymById(String gymId) async {
//     try {
//       print('단일 암장 데이터 가져오기 시작: $gymId');
      
//       final docSnapshot = await _firestore
//           .collection('ClimbingGyms')
//           .doc(gymId)
//           .get()
//           .timeout(
//             const Duration(seconds: 5),
//             onTimeout: () {
//               throw TimeoutException('데이터 가져오기 시간 초과');
//             },
//           );
      
//       if (!docSnapshot.exists) {
//         print('해당 ID의 암장을 찾을 수 없습니다: $gymId');
//         return null;
//       }

//       final data = docSnapshot.data() as Map<String, dynamic>;
//       print('암장 데이터 변환 중: $gymId');
//       print('원본 데이터: $data');
      
//       try {
//         final gym = ClimbingGym.fromJson({
//           'id': docSnapshot.id,
//           ...data,
//         });
//         print('암장 데이터 변환 완료');
//         return gym;
//       } catch (e) {
//         print('암장 데이터 변환 실패: $e');
//         rethrow;
//       }
//     } catch (e) {
//       print('단일 암장 데이터 가져오기 실패: $e');
//       rethrow;
//     }
//   }
// } 