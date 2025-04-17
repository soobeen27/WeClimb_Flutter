import 'package:flutter/material.dart';
import 'package:weclimb_revive/core/constants/color_constants.dart';
import 'package:weclimb_revive/domain/entity/climbing_gym.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// 색상 선택 다이얼로그
Future<String?> showColorSelectionDialog(
  BuildContext context, {
  required String title,
  ClimbingGym? selectedGym,
}) async {
  final size = MediaQuery.of(context).size;
  final screenWidth = size.width;
  final dialogWidth = screenWidth * 0.8;
  final itemSize = dialogWidth * 0.2;
  final profileSize = dialogWidth * 0.25;  // 프로필 이미지 크기 줄임 (0.3 -> 0.25)

  return showDialog<String>(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        contentPadding: EdgeInsets.zero,
        backgroundColor: Colors.grey[100],  // 전체 배경색 설정
        content: Container(
          width: dialogWidth,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (title == '난이도 선택' && selectedGym != null || title == '홀드 색상 선택')
                // 상단 프로필 영역
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: 20),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                  ),
                  child: Column(
                    children: [
                      // 프로필 이미지
                      if (selectedGym != null)
                        Container(
                          width: profileSize,
                          height: profileSize,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 8,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(profileSize / 2),
                            child: selectedGym.profileImageUrl != null
                                ? Image.network(
                                    selectedGym.profileImageUrl!,
                                    fit: BoxFit.cover,
                                  )
                                : Icon(
                                    Icons.location_city,
                                    size: profileSize * 0.6,
                                    color: Colors.grey[400],
                                  ),
                          ),
                        ),
                      if (selectedGym != null)
                        SizedBox(height: 12),
                      // 텍스트 크기 키움
                      Text(
                        title == '홀드 색상 선택' ? '홀드색 선택' : '난이도 선택',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              
              // 그리드 영역
              Flexible(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(24, 8, 24, 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (title == '난이도 선택' && selectedGym != null && selectedGym.grades.isNotEmpty)
                        // 난이도 선택 그리드
                        GridView.builder(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 4,
                            childAspectRatio: 1.0,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                          ),
                          itemCount: selectedGym.grades.length,
                          itemBuilder: (context, index) {
                            final grade = selectedGym.grades[index];
                            return _buildGradeOption(
                              context, 
                              grade['name'].toString(),
                              grade['color'].toString(),
                              itemSize,
                            );
                          },
                        )
                      else if (title == '홀드 색상 선택')
                        // 홀드 색상 선택 그리드
                        GridView.count(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          crossAxisCount: 4,
                          childAspectRatio: 1.0,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                          children: ColorConstants.holdColors.entries.map((entry) {
                            return _buildColorOption(
                              context,
                              entry.key,
                              entry.value,
                              itemSize,
                            );
                          }).toList(),
                        )
                      else
                        // 암장이 선택되지 않은 경우 안내 메시지
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text(
                            '암장을 선택해주세요.',
                            style: TextStyle(fontSize: 16),
                            textAlign: TextAlign.center,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

Widget _buildColorOption(
  BuildContext context,
  String colorName,
  Color color,
  double size,
) {
  // 색상 이름 표시 설정
  String displayName = switch (colorName) {
    '하양' => '흰',
    '빨강' => '빨',
    '주황' => '주',
    '노랑' => '노',
    '초록' => '초',
    '민트' => '민',
    '파랑' => '파',
    '보라' => '보',
    '핑크' => '핑',
    '회색' => '회',
    '검정' => '검',
    '기타' => '기타',
    _ => colorName.substring(0, 1),
  };
  
  return Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: () => Navigator.of(context).pop(colorName),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
        ),
        child: Stack(
          children: [
            if (colorName == '기타')
              Container(
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.blue,
                    width: 7,
                  ),
                ),
              )
            else
              Container(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            Center(
              child: Text(
                displayName,
                style: TextStyle(
                  fontSize: size * 0.25,
                  color: colorName == '기타' ? Colors.white : ColorConstants.getContrastColor(color),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class DiagonalPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    // 검정색 부분 (95%)
    paint.color = Colors.black;
    final blackPath = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width * 0.05, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(blackPath, paint);

    // 노란색 부분 (5%)
    paint.color = Colors.yellow;
    final yellowPath = Path()
      ..moveTo(size.width * 0.05, size.height)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(yellowPath, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

Widget _buildGradeOption(
  BuildContext context,
  String gradeName,
  String colorName,
  double size,
) {
  // '별' 난이도 처리
  if (gradeName == '별') {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => Navigator.of(context).pop(gradeName),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // 더 큰 별 이미지
              SvgPicture.asset(
                'assets/chips/GradesImage/star.svg',
                width: size * 0.9,  // 컨테이너 크기의 70%로 설정
                height: size * 0.9,
              ),
              // 중앙에 겹쳐진 텍스트
              Center(
                child: Text(
                  gradeName,
                  style: TextStyle(
                    fontSize: size * 0.25,
                    color: Colors.white,  // 텍스트 색상을 흰색으로 변경
                    fontWeight: FontWeight.bold,
                    shadows: [
                      // 가독성을 위한 텍스트 그림자 추가
                      Shadow(
                        color: Colors.black.withOpacity(0.5),
                        blurRadius: 2,
                        offset: Offset(1, 1),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 에픽클라임 특수 난이도 처리 (예: 노검, 초검, 파검, 빨검)
  if (gradeName.endsWith('검')) {
    Color borderColor = switch (gradeName) {
      '노검' => Colors.yellow,
      '초검' => Color(0xFF008000), // 진한 초록색
      '파검' => Color(0xFF4FB3E8), // 하늘색/파랑색
      '빨검' => Colors.red,
      _ => Colors.black,
    };
    
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => Navigator.of(context).pop(gradeName),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
          ),
          child: Stack(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: borderColor,
                    width: 7,
                  ),
                ),
              ),
              Center(
                child: Text(
                  gradeName,
                  style: TextStyle(
                    fontSize: size * 0.25,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 기존 난이도 처리
  final color = ColorConstants.getDifficultyColor(gradeName);
  
  return Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: () => Navigator.of(context).pop(gradeName),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: color.opacity < 0.5 && !gradeName.startsWith('B')  // 'B' 시리즈는 테두리 제외
              ? Border.all(color: Colors.black, width: 1)
              : null,
        ),
        child: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            Center(
              child: Text(
                gradeName,
                style: TextStyle(
                  fontSize: size * 0.25,
                  color: ColorConstants.getContrastColor(color),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// 설정 필요 다이얼로그
void showSettingsRequiredDialog(BuildContext context) {
  final size = MediaQuery.of(context).size;
  final screenWidth = size.width;
  final fontSize = screenWidth * 0.04;

  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text(
          '설정 필요',
          style: TextStyle(
            fontSize: fontSize * 1.2,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          '촬영을 시작하기 전에\n난이도와 홀드 색상을 선택해주세요.',
          style: TextStyle(fontSize: fontSize),
        ),
        actions: [
          TextButton(
            child: Text(
              '확인',
              style: TextStyle(fontSize: fontSize),
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      );
    },
  );
}

/// 새 문제 필요 다이얼로그
void showNewProblemRequiredDialog(BuildContext context) {
  final size = MediaQuery.of(context).size;
  final screenWidth = size.width;
  final fontSize = screenWidth * 0.04;

  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text(
          '새 문제 필요',
          style: TextStyle(
            fontSize: fontSize * 1.2,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          '현재 문제의 난이도/홀드 색상을 변경하려면\n먼저 완등 처리하거나 NEW 버튼을 눌러주세요.',
          style: TextStyle(fontSize: fontSize),
        ),
        actions: [
          TextButton(
            child: Text(
              '확인',
              style: TextStyle(fontSize: fontSize),
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      );
    },
  );
}

/// 일반 알림 다이얼로그
Future<void> showAlertDialog({
  required BuildContext context,
  required String title,
  required String message,
  String buttonText = '확인',
}) async {
  final screenSize = MediaQuery.of(context).size;
  final dialogFontSize = screenSize.width * 0.04;

  return showDialog(
    context: context,
    builder:
        (context) => AlertDialog(
          backgroundColor: Colors.black.withOpacity(0.9),
          title: Text(
            title,
            style: TextStyle(
              fontSize: dialogFontSize,
              color: Colors.white,
            ),
          ),
          content: Text(
            message,
            style: TextStyle(
              fontSize: dialogFontSize * 0.8,
              color: Colors.white,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                buttonText,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: dialogFontSize * 0.8,
                ),
              ),
            ),
          ],
        ),
  );
}
