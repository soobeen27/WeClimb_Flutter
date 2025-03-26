import 'dart:async';

import 'package:weclimbRevive/core/dicontainer/dicontainer.dart';
import 'package:weclimbRevive/domain/entity/climbing_gym.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

class GymSearchState {
  final List<ClimbingGym> gyms;
  final List<ClimbingGym> filteredGyms;
  final String searchQuery;

  GymSearchState({
    required this.gyms,
    required this.filteredGyms,
    required this.searchQuery,
  });

  GymSearchState copyWith({
    List<ClimbingGym>? gyms,
    List<ClimbingGym>? filteredGyms,
    String? searchQuery,
  }) {
    return GymSearchState(
      gyms: gyms ?? this.gyms,
      filteredGyms: filteredGyms ?? this.filteredGyms,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class GymSearchViewModel extends AutoDisposeAsyncNotifier<GymSearchState> {
  @override
  GymSearchState build() {
    _fetchGyms();
    return GymSearchState(gyms: [], filteredGyms: [], searchQuery: '');
  }

  Future<void> _fetchGyms() async {
    state = const AsyncValue.loading();
    final gyms = await ref.read(gymUsecaseProvider).excute();
    state = AsyncValue.data(state.value!.copyWith(gyms: gyms));
  }

  void setSearchQuery(String query) {
    state = AsyncValue.data(state.value!.copyWith(searchQuery: query));
    _filterGyms();
  }

  void _filterGyms() {
    if (state.value!.searchQuery == " " || state.value!.searchQuery.isEmpty) {
      state = AsyncValue.data(state.value!.copyWith(filteredGyms: []));
      return;
    }
    final filteredGyms =
        state.value!.gyms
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
