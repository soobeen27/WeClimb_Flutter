// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:cached_network_image/cached_network_image.dart';
// import 'package:weclimbRevive/domain/entities/climbing_gym.dart';
// import 'package:weclimbRevive/presentation/pages/camera_screen.dart';
// import 'package:weclimbRevive/presentation/providers/providers.dart';

// class GymSearchScreen extends ConsumerWidget {
//   const GymSearchScreen({super.key});

//   void _navigateToCameraScreen(BuildContext context, WidgetRef ref, ClimbingGym gym) async {
//     try {
//       print('선택된 암장 ID: ${gym.id}');
      
//       // 최신 암장 정보 가져오기
//       final gymService = ref.read(climbingGymServiceProvider);
//       final updatedGym = await gymService.fetchGymById(gym.id);
      
//       if (updatedGym == null) {
//         print('암장 정보를 가져올 수 없습니다.');
//         if (context.mounted) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(
//               content: Text('암장 정보를 가져올 수 없습니다.'),
//               backgroundColor: Colors.red,
//             ),
//           );
//         }
//         return;
//       }
      
//       print('최신 암장 정보: ${updatedGym.name}, 난이도: ${updatedGym.grades}');
      
//       if (!context.mounted) return;

//       // 카메라 화면으로 이동
//       Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (context) => CameraScreen(selectedGym: updatedGym),
//         ),
//       );
//     } catch (e) {
//       print('카메라 화면 전환 실패: $e');
//       if (context.mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('카메라를 시작할 수 없습니다: $e'),
//             backgroundColor: Colors.red,
//           ),
//         );
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     return WillPopScope(
//       onWillPop: () async {
//         return true;
//       },
//       child: Scaffold(
//         body: SafeArea(
//           child: Column(
//             children: [
//               Padding(
//                 padding: const EdgeInsets.all(16.0),
//                 child: TextField(
//                   onChanged: (query) {
//                     ref.read(gymSearchViewModelProvider.notifier).setSearchQuery(query);
//                   },
//                   decoration: InputDecoration(
//                     hintText: '등반 기록할 암장을 선택해주세요',
//                     prefixIcon: const Icon(Icons.search),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(12),
//                       borderSide: BorderSide.none,
//                     ),
//                     filled: true,
//                     fillColor: Colors.grey[200],
//                     contentPadding: const EdgeInsets.symmetric(
//                       horizontal: 16,
//                       vertical: 12,
//                     ),
//                   ),
//                 ),
//               ),
//               Expanded(
//                 child: Consumer(
//                   builder: (context, ref, child) {
//                     final gymsState = ref.watch(gymSearchViewModelProvider);
                    
//                     return gymsState.when(
//                       data: (gyms) => gyms.isEmpty
//                           ? const Center(
//                               child: Text('검색 결과가 없습니다.'),
//                             )
//                           : ListView.builder(
//                               itemCount: gyms.length,
//                               itemBuilder: (context, index) {
//                                 final gym = gyms[index];
//                                 return ListTile(
//                                   leading: GymProfileImage(gym: gym),
//                                   title: Text(gym.name),
//                                   subtitle: Text(gym.formattedLocation),
//                                   onTap: () => _navigateToCameraScreen(context, ref, gym),
//                                 );
//                               },
//                             ),
//                       loading: () => const Center(
//                         child: CircularProgressIndicator(),
//                       ),
//                       error: (error, stack) => Center(
//                         child: Text('오류가 발생했습니다: $error'),
//                       ),
//                     );
//                   },
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// class GymProfileImage extends StatelessWidget {
//   final ClimbingGym gym;

//   const GymProfileImage({
//     super.key,
//     required this.gym,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return CircleAvatar(
//       backgroundColor: Colors.grey[200],
//       child: gym.profileImageUrl != null
//           ? ClipOval(
//               child: CachedNetworkImage(
//                 imageUrl: gym.profileImageUrl!,
//                 width: 40,
//                 height: 40,
//                 fit: BoxFit.cover,
//                 placeholder: (context, url) => const Center(
//                   child: SizedBox(
//                     width: 20,
//                     height: 20,
//                     child: CircularProgressIndicator(
//                       strokeWidth: 2,
//                     ),
//                   ),
//                 ),
//                 errorWidget: (context, url, error) {
//                   print('이미지 로드 실패 - ${gym.name}: $error');
//                   return _buildFallbackAvatar();
//                 },
//               ),
//             )
//           : _buildFallbackAvatar(),
//     );
//   }

//   Widget _buildFallbackAvatar() {
//     return Text(
//       gym.name.characters.first,
//       style: const TextStyle(color: Colors.black),
//     );
//   }
// } 