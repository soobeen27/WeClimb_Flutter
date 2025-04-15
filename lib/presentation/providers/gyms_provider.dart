import 'package:weclimb_revive/domain/entity/climbing_gym.dart';
import 'package:weclimb_revive/core/dicontainer/dicontainer.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

class _GymsNotifier extends AsyncNotifier<List<ClimbingGym>> {
  @override
  Future<List<ClimbingGym>> build() async {
    final gyms = await ref.read(gymUsecaseProvider).excute();
    return gyms;
  }
}

final gymsProvider = AsyncNotifierProvider<_GymsNotifier, List<ClimbingGym>>(
  _GymsNotifier.new,
);
