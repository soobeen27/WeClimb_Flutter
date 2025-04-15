import 'package:weclimb_revive/domain/entity/banner.dart';
import 'package:weclimb_revive/domain/repository/banner/banner_repository.dart';

abstract class BannerUsecase {
  Future<List<Banner>> fetchBanners();
}

class BannerUsecaseImpl implements BannerUsecase {
  final BannerRepository _bannerRepository;

  BannerUsecaseImpl(this._bannerRepository);

  @override
  Future<List<Banner>> fetchBanners() async {
    return _bannerRepository.fetchBanners();
  }
}
