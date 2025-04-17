import 'package:weclimb_revive/domain/entity/boulder_problem.dart';

/// BoulderProblem 엔티티에 대한 Repository 인터페이스
abstract class BoulderProblemRepository {
  /// 문제 저장 - userId 파라미터 추가
  Future<void> saveProblem(String userId, BoulderProblem problem);
  
  /// 사용자별 문제 목록 조회
  Future<List<BoulderProblem>> getProblemsByUser(String userId);
  
  /// 문제 업데이트 - userId 파라미터 추가
  Future<void> updateProblem(String userId, BoulderProblem problem);
  
  /// 문제 삭제
  Future<void> deleteProblem(String userId, String problemId);
  
  /// 문제 완등 처리
  Future<void> markProblemAsComplete(String userId, String problemId, int tryTimes, int satisfaction);
  
  /// 문제 패스 처리
  Future<void> markProblemAsPassed(String userId, String problemId, int tryTimes);
} 