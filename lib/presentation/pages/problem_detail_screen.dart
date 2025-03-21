import 'dart:io';
import 'package:flutter/material.dart';
import 'package:weclimbRevive/domain/entities/boulder_problem.dart';
import 'package:weclimbRevive/domain/entities/attempt.dart';
import 'package:weclimbRevive/presentation/pages/video_preview_screen.dart';

class ProblemDetailScreen extends StatelessWidget {
  final BoulderProblem problem;

  const ProblemDetailScreen({super.key, required this.problem});

  // 난이도 색상 가져오기
  Color _getDifficultyColor(String difficulty) {
    final Map<String, Color> difficultyColors = {
      '빨': Colors.red,
      '주': Colors.orange,
      '노': Colors.yellow,
      '초': Colors.green,
      '파': Colors.blue,
      '남': Colors.indigo,
      '보': Colors.purple,
      '검': Colors.black,
      '흰': Colors.white,
    };
    return difficultyColors[difficulty] ?? Colors.grey;
  }

  // 홀드 색상 가져오기
  Color _getHoldColor(String holdColor) {
    final Map<String, Color> holdColors = {
      '빨': Colors.red,
      '주': Colors.orange,
      '노': Colors.yellow,
      '초': Colors.green,
      '파': Colors.blue,
      '보': Colors.purple,
      '검': Colors.black,
      '흰': Colors.white,
    };
    // 이모지가 있는 경우 뒷부분만 파싱 (예: '🔴 빨강' -> '빨강')
    String colorName = holdColor;
    if (holdColor.contains(' ')) {
      colorName = holdColor.split(' ').last;
    }

    // '빨강'과 같은 형식일 경우 첫 글자만 가져오기
    if (colorName.length > 1) {
      colorName = colorName.substring(0, 1);
    }

    return holdColors[colorName] ?? Colors.grey;
  }

  // 텍스트 가독성을 위한 대비색 반환
  Color _getContrastColor(Color backgroundColor) {
    return backgroundColor.computeLuminance() > 0.5
        ? Colors.black
        : Colors.white;
  }

  @override
  Widget build(BuildContext context) {
    // 화면 크기 정보 가져오기
    final size = MediaQuery.of(context).size;
    final screenWidth = size.width;
    final screenHeight = size.height;

    // 동적 크기 계산
    final padding = screenWidth * 0.04; // 기본 패딩
    final smallPadding = screenWidth * 0.02; // 작은 패딩
    final iconSize = screenWidth * 0.06; // 아이콘 크기
    final indicatorSize = screenWidth * 0.1; // 난이도 표시기 크기
    final smallIndicatorSize = screenWidth * 0.035; // 작은 난이도 표시기 크기
    final thumbnailSize = screenWidth * 0.15; // 썸네일 크기

    // 폰트 크기
    final titleFontSize = screenWidth * 0.045;
    final subtitleFontSize = screenWidth * 0.04;
    final bodyFontSize = screenWidth * 0.035;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '문제 상세: ${problem.name}',
          style: TextStyle(fontSize: titleFontSize),
        ),
      ),
      body: Column(
        children: [
          // 문제 정보 요약
          _buildProblemSummary(
            context,
            padding,
            smallPadding,
            indicatorSize,
            smallIndicatorSize,
            titleFontSize,
            subtitleFontSize,
            bodyFontSize,
          ),

          // 시도 목록
          Expanded(
            child: _buildAttemptsList(
              context,
              padding,
              smallPadding,
              thumbnailSize,
              iconSize,
              subtitleFontSize,
              bodyFontSize,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProblemSummary(
    BuildContext context,
    double padding,
    double smallPadding,
    double indicatorSize,
    double smallIndicatorSize,
    double titleFontSize,
    double subtitleFontSize,
    double bodyFontSize,
  ) {
    final difficultyColor = _getDifficultyColor(problem.difficulty);
    final holdColor = _getHoldColor(problem.holdColor);

    return Card(
      margin: EdgeInsets.all(padding),
      child: Padding(
        padding: EdgeInsets.all(padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: indicatorSize,
                  height: indicatorSize,
                  decoration: BoxDecoration(
                    color: difficultyColor,
                    shape: BoxShape.circle,
                    border:
                        difficultyColor == Colors.white
                            ? Border.all(
                              color: Colors.black,
                              width: 1,
                            )
                            : null,
                  ),
                  child: Center(
                    child: Text(
                      problem.difficulty,
                      style: TextStyle(
                        color: _getContrastColor(difficultyColor),
                        fontWeight: FontWeight.bold,
                        fontSize: subtitleFontSize,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: padding),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        problem.name,
                        style: TextStyle(
                          fontSize: titleFontSize,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '상태: ${problem.isCompleted ? "완등" : "미완등"}',
                        style: TextStyle(
                          fontSize: bodyFontSize,
                          color:
                              problem.isCompleted
                                  ? Colors.green
                                  : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: padding),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: smallIndicatorSize,
                      height: smallIndicatorSize,
                      decoration: BoxDecoration(
                        color: difficultyColor,
                        shape: BoxShape.circle,
                        border:
                            difficultyColor == Colors.white
                                ? Border.all(
                                  color: Colors.black,
                                  width: 1,
                                )
                                : null,
                      ),
                    ),
                    SizedBox(width: smallPadding),
                    Text(
                      '난이도: ${problem.difficulty}',
                      style: TextStyle(fontSize: bodyFontSize),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Container(
                      width: smallIndicatorSize,
                      height: smallIndicatorSize,
                      decoration: BoxDecoration(
                        color: holdColor,
                        shape: BoxShape.circle,
                        border:
                            holdColor == Colors.white
                                ? Border.all(
                                  color: Colors.black,
                                  width: 1,
                                )
                                : null,
                      ),
                    ),
                    SizedBox(width: smallPadding),
                    Text(
                      '홀드 색상: ${problem.holdColor}',
                      style: TextStyle(fontSize: bodyFontSize),
                    ),
                  ],
                ),
                Text(
                  '시도 횟수: ${problem.attemptsCount}',
                  style: TextStyle(fontSize: bodyFontSize),
                ),
              ],
            ),
            SizedBox(height: smallPadding),
            Text(
              '생성일: ${problem.createdAt.toString().split(' ')[0]}',
              style: TextStyle(fontSize: bodyFontSize),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttemptsList(
    BuildContext context,
    double padding,
    double smallPadding,
    double thumbnailSize,
    double iconSize,
    double subtitleFontSize,
    double bodyFontSize,
  ) {
    // 시도 목록을 역순으로 변환
    final reversedAttempts = problem.attempts.reversed.toList();

    return ListView.builder(
      itemCount: reversedAttempts.length,
      itemBuilder: (context, index) {
        final attempt = reversedAttempts[index];
        // 시도 번호는 원래 순서대로 유지 (전체 길이 - 역순 인덱스)
        final attemptNumber = problem.attempts.length - index;
        return _buildAttemptItem(
          context,
          attempt,
          attemptNumber,
          padding,
          smallPadding,
          thumbnailSize,
          iconSize,
          subtitleFontSize,
          bodyFontSize,
        );
      },
    );
  }

  Widget _buildAttemptItem(
    BuildContext context,
    Attempt attempt,
    int attemptNumber,
    double padding,
    double smallPadding,
    double thumbnailSize,
    double iconSize,
    double subtitleFontSize,
    double bodyFontSize,
  ) {
    return Card(
      margin: EdgeInsets.symmetric(
        horizontal: padding,
        vertical: smallPadding,
      ),
      child: ListTile(
        leading:
            attempt.thumbnailPath != null
                ? ClipRRect(
                  borderRadius: BorderRadius.circular(smallPadding),
                  child: Image.file(
                    File(attempt.thumbnailPath!),
                    width: thumbnailSize,
                    height: thumbnailSize,
                    fit: BoxFit.cover,
                  ),
                )
                : Container(
                  width: thumbnailSize,
                  height: thumbnailSize,
                  color: Colors.grey,
                  child: Icon(
                    Icons.videocam,
                    color: Colors.white,
                    size: iconSize,
                  ),
                ),
        title: Text(
          '시도 #$attemptNumber',
          style: TextStyle(
            fontSize: subtitleFontSize,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          '날짜: ${attempt.createdAt.toString().split(' ')[0]}',
          style: TextStyle(fontSize: bodyFontSize),
        ),
        trailing: IconButton(
          icon: Icon(Icons.play_circle_fill, size: iconSize),
          onPressed:
              () => _openVideoPreview(context, attempt.videoPath),
          color: Colors.blue,
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
        ),
        onTap: () => _openVideoPreview(context, attempt.videoPath),
      ),
    );
  }

  void _openVideoPreview(BuildContext context, String videoPath) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => VideoPreviewScreen(videoPath: videoPath),
      ),
    );
  }
}
