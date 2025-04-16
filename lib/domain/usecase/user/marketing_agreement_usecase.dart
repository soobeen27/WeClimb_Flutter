import 'package:weclimb_revive/domain/entity/user.dart';
import 'package:weclimb_revive/domain/repository/user/user_info_remote_repository.dart';

abstract class MarketingAgreementUseCase {
  Future<void> call({
    required String uid,
    required bool agreement,
  });
}

class MarketingAgreementUseCaseImpl implements MarketingAgreementUseCase {
  final UserInfoRemoteRepository repository;

  MarketingAgreementUseCaseImpl(this.repository);

  @override
  Future<void> call({
    required String uid,
    required bool agreement,
  }) async {
    await repository.updateMarketingAgreement(uid: uid, agreement: agreement);
  }
}