import 'package:weclimb_revive/domain/repository/boulder_problem/boulder_problem_delete_repository.dart';

abstract class DeleteBoulderProblemUsecase {
  Future<void> execute(String uid);
}

class DeleteBoulderProblemUsecaseImpl implements DeleteBoulderProblemUsecase {
  final BoulderProblemDeleteRepository _repository;

  DeleteBoulderProblemUsecaseImpl(this._repository);

  @override
  Future<void> execute(String uid) async {
    await _repository.deleteBoulderProblem(uid);
  }
}
