// import 'package:flutter/material.dart';
// import 'package:camera/camera.dart';
// import 'package:weclimbRevive/presentation/viewmodels/camera_view_model.dart';
// import 'dart:io' show Platform;
// import 'package:flutter/foundation.dart';

// /// 카메라 미리보기 위젯
// class CameraPreviewWidget extends StatelessWidget {
//   final CameraViewModel viewModel;
//   final double topPadding;
//   final double bottomPadding;
//   final double titleFontSize;

//   const CameraPreviewWidget({
//     super.key,
//     required this.viewModel,
//     required this.topPadding,
//     required this.bottomPadding,
//     required this.titleFontSize,
//   });

//   @override
//   Widget build(BuildContext context) {
//     // 화면 크기 정보
//     final size = MediaQuery.of(context).size;
//     final screenHeight = size.height;
//     final screenWidth = size.width;

//     final controller = viewModel.controller;
    
//     // 카메라가 초기화되지 않은 경우
//     if (controller == null || !controller.value.isInitialized) {
//       return const Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             CircularProgressIndicator(
//               color: Colors.white,
//             ),
//             SizedBox(height: 16),
//             Text(
//               '카메라 초기화 중...',
//               style: TextStyle(color: Colors.white),
//             ),
//           ],
//         ),
//       );
//     }

//     // 카메라 에러 발생 시
//     if (controller.value.hasError) {
//       return Center(
//         child: Text(
//           '카메라 오류가 발생했습니다.\n${controller.value.errorDescription}',
//           style: const TextStyle(color: Colors.white),
//           textAlign: TextAlign.center,
//         ),
//       );
//     }

//     // 카메라 미리보기 크기 계산
//     final previewHeight = screenHeight - topPadding - bottomPadding;
//     final previewWidth = screenWidth;
    
//     // 목표 비율 설정 (9:16)
//     final targetRatio = 9.0 / 16.0;
    
//     print('=== 카메라 미리보기 계산 ===');
//     print('화면 크기: ${previewWidth.toStringAsFixed(1)} x ${previewHeight.toStringAsFixed(1)}');
//     print('목표 비율 (9:16): ${targetRatio.toStringAsFixed(3)}');
    
//     // 화면을 꽉 채우기 위한 스케일 계산
//     double scale = 1.0;
//     double displayRatio = targetRatio;

//     if (Platform.isAndroid) {
//       // 안드로이드에서는 화면 너비에 맞추고 높이를 조정
//       final cameraRatio = controller.value.aspectRatio;
//       print('카메라 원본 비율: ${cameraRatio.toStringAsFixed(3)}');
      
//       // 화면 너비를 기준으로 높이 계산
//       final targetHeight = previewWidth / targetRatio;
//       scale = previewHeight / targetHeight;
      
//       print('안드로이드 계산:');
//       print('목표 높이: ${targetHeight.toStringAsFixed(1)}');
//       print('계산된 스케일: ${scale.toStringAsFixed(3)}');
//     } else {
//       // iOS에서는 기존 방식 유지
//       final scaledWidth = previewHeight * targetRatio;
//       scale = previewWidth / scaledWidth;
      
//       print('iOS 계산:');
//       print('스케일된 너비: ${scaledWidth.toStringAsFixed(1)}');
//       print('계산된 스케일: ${scale.toStringAsFixed(3)}');
//     }

//     return Container(
//       padding: EdgeInsets.only(
//         top: topPadding,
//         bottom: bottomPadding,
//       ),
//       child: ClipRRect(
//         borderRadius: BorderRadius.circular(0),
//         child: Transform.scale(
//           scale: scale,
//           alignment: Alignment.center,
//           child: Center(
//             child: AspectRatio(
//               aspectRatio: targetRatio,
//               child: CameraPreview(
//                 controller,
//                 child: Container(
//                   decoration: BoxDecoration(
//                     border: Border.all(
//                       color: Colors.transparent,
//                       width: 0,
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
