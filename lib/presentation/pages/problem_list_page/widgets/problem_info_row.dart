// import 'package:flutter/material.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:weclimbRevive/core/constants/color_constants.dart';

// class ProblemInfoRow extends StatelessWidget {
//   final String label;
//   final String? svgAsset;
//   final Widget? trailing;
//   final double svgWidth;
//   final double svgHeight;

//   const ProblemInfoRow({
//     super.key,
//     required this.label,
//     this.svgAsset,
//     this.trailing,
//     this.svgWidth = 16,
//     this.svgHeight = 16,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Text(
//           label,
//           style: const TextStyle(
//             fontSize: 16,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//         if (svgAsset != null)
//           SvgPicture.asset(
//             svgAsset!,
//             width: svgWidth,
//             height: svgHeight,
//           )
//         else if (trailing != null)
//           trailing!,
//       ],
//     );
//   }
// }

// class ProblemAttemptRow extends StatelessWidget {
//   final int attempts;
//   final double width;
//   final double height;

//   const ProblemAttemptRow({
//     super.key,
//     required this.attempts,
//     this.width = 48,
//     this.height = 24,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return ProblemInfoRow(
//       label: "시도",
//       trailing: SizedBox(
//         width: width,
//         child: Text(
//           "$attempts",
//           textAlign: TextAlign.right,
//           style: const TextStyle(
//             fontSize: 16,
//             color: Color(0xFF8726E3),
//             fontWeight: FontWeight.w500,
//           ),
//         ),
//       ),
//     );
//   }
// }

// class ProblemSatisfactionRow extends StatelessWidget {
//   final bool isCompleted;
//   final int? satisfaction;

//   const ProblemSatisfactionRow({
//     super.key,
//     required this.isCompleted,
//     this.satisfaction,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return ProblemInfoRow(
//       label: "만족도",
//       trailing: isCompleted
//           ? satisfaction == null
//               ? const Text(
//                   "패스",
//                   style: TextStyle(
//                     fontSize: 16,
//                     color: Colors.black,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 )
//               : Row(
//                   children: List.generate(
//                     5,
//                     (index) => Padding(
//                       padding: const EdgeInsets.only(left: 2),
//                       child: Icon(
//                         index < (satisfaction ?? 0)
//                             ? Icons.star_rounded
//                             : Icons.star_border_rounded,
//                         size: 20,
//                         color: index < (satisfaction ?? 0)
//                             ? const Color(0xFF8726E3)
//                             : Colors.grey[300],
//                       ),
//                     ),
//                   ),
//                 )
//           : const Text(
//               "시도 중",
//               style: TextStyle(
//                 fontSize: 16,
//                 color: Colors.black,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//     );
//   }
// }
