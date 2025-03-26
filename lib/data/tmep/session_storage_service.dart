// import 'dart:convert';
// import 'dart:io';
// import 'package:path_provider/path_provider.dart';
// import 'package:weclimbRevive/domain/entities/climbing_session.dart';
// import 'package:weclimbRevive/core/constants/app_constants.dart';

// class SessionStorageService {
//   // 파일 경로 가져오기
//   Future<String> get _filePath async {
//     final directory = await getApplicationDocumentsDirectory();
//     return '${directory.path}/${AppConstants.sessionsFileName}';
//   }

//   // 파일이 존재하는지 확인
//   Future<bool> _fileExists() async {
//     final path = await _filePath;
//     final file = File(path);
//     return file.exists();
//   }

//   // 모든 등반 세션 불러오기
//   Future<List<ClimbingSession>> loadSessions() async {
//     try {
//       // 파일이 존재하는지 확인
//       final exists = await _fileExists();
//       if (!exists) {
//         print('저장된 세션 파일이 없습니다.');
//         return [];
//       }

//       // 파일 읽기
//       final path = await _filePath;
//       final file = File(path);
//       final contents = await file.readAsString();

//       print('로드된 세션 파일 내용: $contents');

//       if (contents.isEmpty) {
//         print('세션 파일이 비어 있습니다.');
//         return [];
//       }

//       // JSON 파싱
//       final List<dynamic> decodedList = jsonDecode(contents);
//       print('디코딩된 세션 개수: ${decodedList.length}');

//       final sessions =
//           decodedList
//               .map((item) => ClimbingSession.fromJson(item))
//               .toList();

//       print('변환된 세션 개수: ${sessions.length}');
//       return sessions;
//     } catch (e) {
//       print('세션 로드 오류: $e');
//       return [];
//     }
//   }

//   // 새 등반 세션 저장
//   Future<bool> saveSession(ClimbingSession session) async {
//     try {
//       // 기존 세션 불러오기
//       final sessions = await loadSessions();

//       // 최근 세션을 앞에 추가
//       sessions.insert(0, session);

//       // 최대 50개 세션만 저장
//       if (sessions.length > AppConstants.maxSessionsToStore) {
//         sessions.removeRange(
//           AppConstants.maxSessionsToStore,
//           sessions.length,
//         );
//       }

//       // JSON으로 변환
//       final String sessionsJson = jsonEncode(
//         sessions.map((s) => s.toJson()).toList(),
//       );

//       print('저장할 세션 JSON: $sessionsJson');

//       // 파일에 쓰기
//       final path = await _filePath;
//       final file = File(path);
//       await file.writeAsString(sessionsJson);

//       print('세션이 파일에 저장되었습니다: $path');
//       return true;
//     } catch (e) {
//       print('세션 저장 오류: $e');
//       return false;
//     }
//   }

//   // 모든 세션 삭제
//   Future<bool> clearAllSessions() async {
//     try {
//       final path = await _filePath;
//       final file = File(path);

//       // 파일이 존재하는지 확인
//       final exists = await file.exists();
//       if (!exists) {
//         print('삭제할 세션 파일이 없습니다.');
//         return true;
//       }

//       // 파일 삭제
//       await file.delete();
//       print('세션 파일이 삭제되었습니다.');
//       return true;
//     } catch (e) {
//       print('세션 삭제 오류: $e');
//       return false;
//     }
//   }
// }
