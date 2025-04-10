import 'package:weclimb_revive/domain/entity/banner.dart';
import 'package:weclimb_revive/core/dicontainer/dicontainer.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

class _BannerNotifier extends AsyncNotifier<List<Banner>> {
  @override
  Future<List<Banner>> build() async {
    final banners = await ref.read(bannerUsecaseProvider).fetchBanners();
    return banners;
  }
}

final bannerProvider = AsyncNotifierProvider<_BannerNotifier, List<Banner>>(
  _BannerNotifier.new,
);
