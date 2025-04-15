import 'package:weclimb_revive/data/data_source/banner/banner_datasource.dart';
import 'package:weclimb_revive/domain/entity/banner.dart';
import 'package:weclimb_revive/domain/repository/banner/banner_repository.dart';

class BannerRepositoryImpl implements BannerRepository {
  final BannerDataSource _bannerDataSource;

  BannerRepositoryImpl(this._bannerDataSource);

  @override
  Future<List<Banner>> fetchBanners() async {
    return _bannerDataSource.fetchBanners();
  }
}
