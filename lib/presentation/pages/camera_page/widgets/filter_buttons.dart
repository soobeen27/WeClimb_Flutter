// import 'package:flutter/material.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'dart:developer' as developer;

// /// 기본 필터 버튼 위젯
// class FilterButton extends StatelessWidget {
//   final String text;
//   final VoidCallback? onTap;
//   final bool isEnabled;
//   final double width;
//   final double fontSize;
//   final String? colorChipAsset;  // SVG 컬러칩 에셋 경로

//   const FilterButton({
//     super.key,
//     required this.text,
//     this.onTap,
//     this.isEnabled = true,
//     required this.width,
//     required this.fontSize,
//     this.colorChipAsset,  // 컬러칩 에셋 추가
//   });

//   @override
//   Widget build(BuildContext context) {
//     final buttonColor = isEnabled ? Colors.white : Colors.grey.shade300;
//     final textColor = isEnabled ? Colors.black : Colors.grey.shade600;

//     if (kDebugMode) {
//       developer.log('FilterButton build - text: $text, colorChipAsset: $colorChipAsset', name: 'FilterButton');
//     }

//     return Container(
//       margin: EdgeInsets.only(bottom: width * 0.2),  
//       width: width,
//       height: width * 0.6,  // 버튼 높이 낮춤
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(width * 0.35),  // radius 증가
//         color: buttonColor,
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.2),
//             blurRadius: 4,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Material(
//         color: Colors.transparent,
//         child: InkWell(
//           borderRadius: BorderRadius.circular(width * 0.35),  // radius 증가
//           splashColor: Colors.transparent,
//           highlightColor: Colors.transparent,
//           onTap: isEnabled ? () {
//             if (kDebugMode) {
//               developer.log('FilterButton tapped - text: $text', name: 'FilterButton');
//             }
//             onTap?.call();
//           } : null,
//           child: Stack(
//             alignment: Alignment.center,
//             children: [
//               if (colorChipAsset != null)
//                 Center(
//                   child: Container(
//                     width: width * 0.4,
//                     height: width * 0.4,
//                     decoration: BoxDecoration(
//                       color: Colors.transparent,
//                       shape: BoxShape.circle,
//                     ),
//                     child: SvgPicture.asset(
//                       colorChipAsset!,
//                       fit: BoxFit.contain,
//                       placeholderBuilder: (context) {
//                         if (kDebugMode) {
//                           developer.log('SVG 로드 실패: $colorChipAsset', name: 'FilterButton');
//                         }
//                         return Container(
//                           width: width * 0.4,
//                           height: width * 0.4,
//                           decoration: BoxDecoration(
//                             shape: BoxShape.circle,
//                             color: Colors.grey.shade300,
//                           ),
//                           child: Center(
//                             child: Text(
//                               text.isEmpty ? '?' : text,
//                               style: TextStyle(
//                                 color: Colors.black,
//                                 fontSize: fontSize * 0.8,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//                   ),
//                 )
//               else if (text.isNotEmpty)
//                 Center(
//                   child: Text(
//                     text == '홀드' ? '홀드색' : text,
//                     style: TextStyle(
//                       color: textColor, 
//                       fontSize: fontSize * 1.15,
//                       fontWeight: FontWeight.w600,
//                     ),
//                     textAlign: TextAlign.center,
//                   ),
//                 ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// /// 색상이 포함된 필터 버튼 위젯
// class ColorFilterButton extends StatelessWidget {
//   final String text;
//   final Color color;
//   final VoidCallback onTap;
//   final bool isEnabled;
//   final double width;
//   final double fontSize;

//   const ColorFilterButton({
//     super.key,
//     required this.text,
//     required this.color,
//     required this.onTap,
//     this.isEnabled = true,
//     required this.width,
//     required this.fontSize,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final buttonColor =
//         isEnabled ? Colors.white : Colors.grey.shade300;
//     final textColor = isEnabled ? Colors.black : Colors.grey.shade600;

//     return Container(
//       margin: EdgeInsets.only(bottom: width * 0.15),
//       width: width,
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(width * 0.25),
//         color: buttonColor,
//         border: Border.all(color: Colors.black, width: 1),
//       ),
//       child: Material(
//         color: Colors.transparent,
//         child: InkWell(
//           borderRadius: BorderRadius.circular(width * 0.25),
//           splashColor: Colors.transparent,
//           highlightColor: Colors.transparent,
//           onTap: isEnabled ? onTap : null,
//           child: Container(
//             padding: EdgeInsets.symmetric(
//               horizontal: width * 0.15,
//               vertical: width * 0.15,
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Container(
//                   width: width * 0.25,
//                   height: width * 0.25,
//                   decoration: BoxDecoration(
//                     color: color,
//                     shape: BoxShape.circle,
//                     border:
//                         color == Colors.white
//                             ? Border.all(
//                               color: Colors.black,
//                               width: 1,
//                             )
//                             : null,
//                   ),
//                 ),
//                 SizedBox(width: width * 0.08),
//                 Flexible(
//                   child: Text(
//                     text,
//                     style: TextStyle(
//                       color: textColor,
//                       fontSize: fontSize * 0.9,
//                     ),
//                     textAlign: TextAlign.center,
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
