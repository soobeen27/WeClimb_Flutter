import 'dart:async';

import 'package:weclimb_revive/core/dicontainer/dicontainer.dart';
import 'package:weclimb_revive/domain/entity/climbing_gym.dart';
import 'package:weclimb_revive/presentation/providers/gyms_provider.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

class GymSearchState {
  final List<ClimbingGym> filteredGyms;
  final String searchQuery;

  GymSearchState({required this.filteredGyms, required this.searchQuery});

  GymSearchState copyWith({
    List<ClimbingGym>? gyms,
    List<ClimbingGym>? filteredGyms,
    String? searchQuery,
  }) {
    return GymSearchState(
      filteredGyms: filteredGyms ?? this.filteredGyms,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class GymSearchViewModel extends AutoDisposeAsyncNotifier<GymSearchState> {
  @override
  GymSearchState build() {
    return GymSearchState(filteredGyms: [], searchQuery: '');
  }

  void setSearchQuery(String query) {
    state = AsyncValue.data(state.value!.copyWith(searchQuery: query));
    _filterGyms();
  }

  void _filterGyms() {
    final gyms = ref.read(gymsProvider).value ?? [];
    if (state.value!.searchQuery == " " || state.value!.searchQuery.isEmpty) {
      state = AsyncValue.data(state.value!.copyWith(filteredGyms: []));
      return;
    }
    final filteredGyms =
        gyms
            .where(
              (gym) =>
                  gym.name.toLowerCase().contains(state.value!.searchQuery),
            )
            .toList();
    state = AsyncValue.data(state.value!.copyWith(filteredGyms: filteredGyms));
  }
}

final gymSearchViewModel =
    AutoDisposeAsyncNotifierProvider<GymSearchViewModel, GymSearchState>(
      () => GymSearchViewModel(),
    );
