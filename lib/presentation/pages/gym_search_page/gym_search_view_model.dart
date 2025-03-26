// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:weclimbRevive/domain/entities/climbing_gym.dart';
// import 'package:weclimbRevive/data/datasources/climbing_gym_service.dart';

// class GymSearchViewModel extends StateNotifier<AsyncValue<List<ClimbingGym>>> {
//   final ClimbingGymService _gymService;
//   List<ClimbingGym> _allGyms = [];
//   String _searchQuery = '';

//   GymSearchViewModel(this._gymService) : super(const AsyncValue.loading()) {
//     print('GymSearchViewModel 초기화');
//     _initializeGyms();
//   }

//   Future<void> _initializeGyms() async {
//     print('암장 데이터 초기화 시작');
//     if (mounted) {
//       state = const AsyncValue.loading();
//     }

//     try {
//       _allGyms = await _gymService.fetchClimbingGyms();
//       print('가져온 암장 수: ${_allGyms.length}');
      
//       if (!mounted) return;
      
//       if (_allGyms.isEmpty) {
//         state = const AsyncValue.data([]);
//         return;
//       }

//       _filterGyms();
//     } catch (e, stack) {
//       print('암장 데이터 초기화 오류: $e');
//       print('Stack trace: $stack');
//       if (mounted) {
//         state = AsyncValue.error(e, stack);
//       }
//     }
//   }

//   void setSearchQuery(String query) {
//     print('검색어 설정: $query');
//     _searchQuery = query.toLowerCase();
//     _filterGyms();
//   }

//   void _filterGyms() {
//     if (!mounted) return;

//     if (_searchQuery.isEmpty) {
//       print('검색어 없음, 전체 암장 표시: ${_allGyms.length}개');
//       state = AsyncValue.data(_allGyms);
//       return;
//     }

//     final filteredGyms = _allGyms.where((gym) {
//       return gym.name.toLowerCase().contains(_searchQuery);
//     }).toList();

//     print('검색 결과: ${filteredGyms.length}개 암장 찾음');
//     state = AsyncValue.data(filteredGyms);
//   }

//   @override
//   void dispose() {
//     print('GymSearchViewModel 해제');
//     super.dispose();
//   }
// } 