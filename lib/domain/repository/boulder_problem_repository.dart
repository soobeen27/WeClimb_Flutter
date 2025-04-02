import 'package:weclimb_revive/domain/entity/boulder_problem.dart';

/// BoulderProblem 엔티티에 대한 Repository 인터페이스
abstract class BoulderProblemRepository {
  /// 문제 저장
  Future<void> saveProblem(BoulderProblem problem);
  
  /// 사용자별 문제 목록 조회
  Future<List<BoulderProblem>> getProblemsByUser(String userId);
  
  /// 문제 업데이트
  Future<void> updateProblem(BoulderProblem problem);
  
  /// 문제 삭제
  Future<void> deleteProblem(String problemId);
} 