import 'package:weclimb_revive/domain/entity/banner.dart';

abstract class BannerRepository {
  Future<List<Banner>> fetchBanners();
}
