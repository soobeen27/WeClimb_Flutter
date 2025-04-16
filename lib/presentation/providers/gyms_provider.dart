import 'package:weclimb_revive/domain/entity/climbing_gym.dart';
import 'package:weclimb_revive/core/dicontainer/dicontainer.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

class _GymsNotifier extends AsyncNotifier<List<ClimbingGym>> {
  @override
  Future<List<ClimbingGym>> build() async {
    final gyms = await ref.read(gymUsecaseProvider).excute();
    return gyms;
  }

  ClimbingGym? getGymByName(String gymName) {
    final gyms = state.value;
    if (gyms == null) return null;
    return gyms.firstWhere((gym) => gym.name == gymName);
  }
}

final gymsProvider = AsyncNotifierProvider<_GymsNotifier, List<ClimbingGym>>(
  _GymsNotifier.new,
);

final currentGymProvider = Provider<List<ClimbingGym>?>((ref) {
  final gymsAsync = ref.watch(gymsProvider);
  return gymsAsync.maybeWhen(
    data: (data) => data,
    error: (error, stack) => null,
    loading: () => null,
    orElse: () => null,
  );
});
