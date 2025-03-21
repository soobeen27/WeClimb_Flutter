import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:weclimbRevive/domain/entities/climbing_session.dart';
import 'package:weclimbRevive/data/datasources/session_storage_service.dart';
import 'package:weclimbRevive/core/constants/app_constants.dart';

class ClimbingHistoryScreen extends StatefulWidget {
  const ClimbingHistoryScreen({super.key});

  @override
  State<ClimbingHistoryScreen> createState() =>
      _ClimbingHistoryScreenState();
}

class _ClimbingHistoryScreenState
    extends State<ClimbingHistoryScreen> {
  final SessionStorageService _sessionStorageService =
      SessionStorageService();
  List<ClimbingSession> _sessions = [];
  bool _isLoading = true;
  String _storageLocation = '';

  @override
  void initState() {
    super.initState();
    _loadSessions();
    _getStorageLocation();
  }

  // 저장 위치 가져오기
  Future<void> _getStorageLocation() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      setState(() {
        _storageLocation = directory.path;
      });
    } catch (e) {
      print('저장 위치 가져오기 오류: $e');
    }
  }

  Future<void> _loadSessions() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final sessions = await _sessionStorageService.loadSessions();

      if (mounted) {
        setState(() {
          _sessions = sessions;
          _isLoading = false;
        });
      }

      // 디버그 정보 출력
      print('로드된 세션 수: ${sessions.length}');
      for (var i = 0; i < sessions.length && i < 5; i++) {
        final session = sessions[i];
        print(
          '세션 $i: ${session.date}, 문제: ${session.totalProblems}, 완등: ${session.completedProblems}',
        );
      }
    } catch (e) {
      print('세션 로딩 오류: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${AppConstants.sessionLoadErrorMessage}: $e',
            ),
            backgroundColor: AppConstants.errorColor,
          ),
        );
      }
    }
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
    final largeIconSize = screenWidth * 0.12; // 큰 아이콘 크기

    // 폰트 크기
    final titleFontSize = screenWidth * 0.045;
    final subtitleFontSize = screenWidth * 0.04;
    final bodyFontSize = screenWidth * 0.035;
    final smallFontSize = screenWidth * 0.03;

    // 로딩 인디케이터
    final loadingIndicator = Center(
      child: CircularProgressIndicator(
        strokeWidth: screenWidth * 0.01,
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppConstants.climbingHistoryTitle,
          style: TextStyle(fontSize: titleFontSize),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, size: iconSize),
            onPressed: _loadSessions,
            tooltip: AppConstants.refreshTooltip,
          ),
          if (_sessions.isNotEmpty)
            IconButton(
              icon: Icon(Icons.delete, size: iconSize),
              onPressed:
                  () => _showClearConfirmationDialog(
                    context,
                    titleFontSize,
                    bodyFontSize,
                  ),
              tooltip: AppConstants.deleteTooltip,
            ),
        ],
      ),
      body:
          _isLoading
              ? loadingIndicator
              : _sessions.isEmpty
              ? _buildEmptyState(
                largeIconSize,
                padding,
                subtitleFontSize,
                bodyFontSize,
                smallFontSize,
              )
              : _buildSessionsList(
                padding,
                smallPadding,
                subtitleFontSize,
                bodyFontSize,
                smallFontSize,
              ),
    );
  }

  Widget _buildEmptyState(
    double largeIconSize,
    double padding,
    double subtitleFontSize,
    double bodyFontSize,
    double smallFontSize,
  ) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history,
            size: largeIconSize,
            color: Colors.grey[400],
          ),
          SizedBox(height: padding),
          Text(
            AppConstants.noSessionsMessage,
            style: TextStyle(
              fontSize: subtitleFontSize,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: padding * 0.5),
          Text(
            AppConstants.sessionsWillAppearMessage,
            style: TextStyle(
              fontSize: bodyFontSize,
              color: AppConstants.secondaryTextColor,
            ),
          ),
          if (_storageLocation.isNotEmpty) ...[
            SizedBox(height: padding * 1.5),
            Text(
              '저장 위치: $_storageLocation',
              style: TextStyle(
                fontSize: smallFontSize,
                color: AppConstants.secondaryTextColor,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSessionsList(
    double padding,
    double smallPadding,
    double subtitleFontSize,
    double bodyFontSize,
    double smallFontSize,
  ) {
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.all(padding),
            itemCount: _sessions.length,
            itemBuilder: (context, index) {
              final session = _sessions[index];
              final formattedDate = DateFormat(
                AppConstants.dateTimeFormat,
              ).format(session.date);

              return Card(
                margin: EdgeInsets.only(bottom: padding),
                elevation: 2,
                child: Padding(
                  padding: EdgeInsets.all(padding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        formattedDate,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: subtitleFontSize,
                        ),
                      ),
                      SizedBox(height: smallPadding),
                      _buildSessionDetail(
                        '총 등반 시간',
                        session.duration,
                        bodyFontSize,
                      ),
                      _buildSessionDetail(
                        '총 문제 수',
                        '${session.totalProblems}개',
                        bodyFontSize,
                      ),
                      _buildSessionDetail(
                        '완료한 문제',
                        '${session.completedProblems}개',
                        bodyFontSize,
                      ),
                      _buildSessionDetail(
                        '총 시도 횟수',
                        '${session.totalAttempts}회',
                        bodyFontSize,
                      ),
                      if (session.deletedVideos > 0)
                        _buildSessionDetail(
                          '삭제된 비디오',
                          '${session.deletedVideos}개',
                          bodyFontSize,
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        if (_storageLocation.isNotEmpty)
          Padding(
            padding: EdgeInsets.all(smallPadding),
            child: Text(
              '저장 위치: $_storageLocation/${AppConstants.sessionsFileName}',
              style: TextStyle(
                fontSize: smallFontSize,
                color: AppConstants.secondaryTextColor,
              ),
              textAlign: TextAlign.center,
            ),
          ),
      ],
    );
  }

  Widget _buildSessionDetail(
    String label,
    String value,
    double fontSize,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: fontSize * 0.3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: fontSize,
              color: Colors.black87,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showClearConfirmationDialog(
    BuildContext context,
    double titleFontSize,
    double bodyFontSize,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(
              AppConstants.deleteConfirmTitle,
              style: TextStyle(fontSize: titleFontSize),
            ),
            content: Text(
              '모든 등반 기록을 삭제하시겠습니까?\n'
              '등반 기록 파일이 영구적으로 삭제됩니다.\n'
              '이 작업은 되돌릴 수 없습니다.',
              style: TextStyle(fontSize: bodyFontSize),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(
                  AppConstants.cancelButtonText,
                  style: TextStyle(fontSize: bodyFontSize),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: TextButton.styleFrom(
                  foregroundColor: AppConstants.errorColor,
                ),
                child: Text(
                  AppConstants.deleteButtonText,
                  style: TextStyle(fontSize: bodyFontSize),
                ),
              ),
            ],
          ),
    );

    if (result == true) {
      try {
        await _sessionStorageService.clearAllSessions();
        setState(() {
          _sessions = [];
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                AppConstants.allSessionsDeletedMessage,
                style: TextStyle(fontSize: bodyFontSize),
              ),
            ),
          );
        }
      } catch (e) {
        print('세션 삭제 오류: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '${AppConstants.sessionDeleteErrorMessage}: $e',
                style: TextStyle(fontSize: bodyFontSize),
              ),
            ),
          );
        }
      }
    }
  }
}
