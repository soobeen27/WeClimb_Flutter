// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'dart:io' show Platform;
// import 'package:weclimbRevive/presentation/viewmodels/video_player_view_model.dart';
// import 'package:weclimbRevive/main.dart';
// import 'package:video_player/video_player.dart';

// class VideoPreviewScreen extends ConsumerWidget {
//   final String videoPath;

//   const VideoPreviewScreen({super.key, required this.videoPath});

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     return _VideoPlayer(videoPath: videoPath);
//   }
// }

// class _VideoPlayer extends ConsumerWidget {
//   final String videoPath;

//   const _VideoPlayer({required this.videoPath});

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final viewModel = ref.watch(
//       videoPlayerViewModelProvider(videoPath),
//     );
//     final screenSize = MediaQuery.of(context).size;

//     return WillPopScope(
//       onWillPop: () async {
//         if (viewModel.isInitialized) {
//           viewModel.cleanup(); // 화면을 나가기 전에 리소스 정리
//         }
//         return true;
//       },
//       child: Scaffold(
//         backgroundColor: Colors.black,
//         body:
//             viewModel.isInitialized
//                 ? GestureDetector(
//                   onTap: () {
//                     if (viewModel.isInitialized) {
//                       viewModel.cleanup(); // 화면 터치로 나갈 때도 리소스 정리
//                     }
//                     Navigator.pop(context);
//                   },
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       // 비디오의 원본 비율 계산
//                       Builder(
//                         builder: (context) {
//                           // 비디오 원본 크기
//                           final videoWidth =
//                               viewModel.controller.value.size.width;
//                           final videoHeight =
//                               viewModel.controller.value.size.height;

//                           // 비디오 비율 계산
//                           final videoRatio = videoWidth / videoHeight;

//                           // 화면 너비에 맞게 높이 계산
//                           final calculatedHeight =
//                               screenSize.width / videoRatio;

//                           // 안드로이드에서만 비디오 크기를 확대
//                           if (Platform.isAndroid) {
//                             // 좌우 여백 없이 표시하기 위해 스케일 적용
//                             return Container(
//                               width: screenSize.width,
//                               height: calculatedHeight,
//                               alignment: Alignment.center,
//                               child: Transform.scale(
//                                 scale: 1.8, // 안드로이드에서 20% 확대
//                                 child: SizedBox(
//                                   width: screenSize.width,
//                                   height: calculatedHeight,
//                                   child: VideoPlayer(
//                                     viewModel.controller,
//                                   ),
//                                 ),
//                               ),
//                             );
//                           } else {
//                             // iOS는 기존 방식 유지
//                             return SizedBox(
//                               width: screenSize.width,
//                               height: calculatedHeight,
//                               child: VideoPlayer(
//                                 viewModel.controller,
//                               ),
//                             );
//                           }
//                         },
//                       ),
//                     ],
//                   ),
//                 )
//                 : const Center(
//                   child: CircularProgressIndicator(
//                     color: Colors.white,
//                   ),
//                 ),
//       ),
//     );
//   }
// }
