import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weclimb_revive/domain/entity/climbing_gym.dart';
import 'package:weclimb_revive/presentation/pages/gym_search_page/widgets/gym_favourite_button.dart';
import 'package:weclimb_revive/presentation/pages/camera_page/camera_screen.dart';
import 'package:weclimb_revive/presentation/widgets/record_type_bottom_sheet.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:weclimb_revive/core/constants/color_constants.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:io' show Platform;

class GymDetailPage extends ConsumerWidget {
  const GymDetailPage({super.key});

  Future<void> _launchUrl(String url) async {
    try {
      print('Launching URL: $url'); // URL 확인용 로그
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        print('Could not launch $url');
      }
    } catch (e) {
      print('Error launching URL: $e');
    }
  }

  Future<void> _launchInstagram(String username) async {
    // 먼저 인스타그램 앱으로 열기 시도
    final appUrl = Uri.parse('instagram://user?username=$username');
    if (await canLaunchUrl(appUrl)) {
      await launchUrl(appUrl);
    } else {
      // 앱이 없으면 웹으로 열기
      final webUrl = Uri.parse('https://www.instagram.com/$username');
      if (await canLaunchUrl(webUrl)) {
        await launchUrl(webUrl, mode: LaunchMode.externalApplication);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gym = ModalRoute.of(context)!.settings.arguments as ClimbingGym;
    print('Instagram Link: ${gym.instagramLink}'); // 인스타그램 링크 확인용 로그

    void showRecordBottomSheet() {
      showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        isScrollControlled: true,
        useSafeArea: true,
        barrierColor: Colors.black.withOpacity(0.5),
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.95,
        ),
        builder:
            (context) => Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Padding(
                padding: EdgeInsets.only(
                  bottom:
                      MediaQuery.of(context).viewInsets.bottom +
                      MediaQuery.of(context).padding.bottom,
                ),
                child: RecordTypeBottomSheet(
                  onVideoRecord: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CameraPage(selectedGym: gym),
                      ),
                    );
                  },
                  gymName: gym.name,
                ),
              ),
            ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: SvgPicture.asset(
            'assets/icons/chevronLeftIcon.svg',
            width: 24,
            height: 24,
            color: Colors.black,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          GymFavouriteButton(gymName: gym.name),
          const SizedBox(width: 16),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildProfileSection(gym)),
          SliverPersistentHeader(
            pinned: true,
            delegate: _SliverAppBarDelegate(
              minHeight: 56,
              maxHeight: 56,
              child: Container(
                color: Colors.white,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: SegmentedButton<int>(
                            showSelectedIcon: false,
                            segments: const [
                              ButtonSegment<int>(
                                value: 0,
                                label: Text(
                                  '정보',
                                  style: TextStyle(fontSize: 16),
                                ),
                              ),
                            ],
                            selected: const {0},
                            onSelectionChanged: (Set<int> newSelection) {},
                            style: ButtonStyle(
                              backgroundColor: MaterialStateProperty.all(
                                Colors.transparent,
                              ),
                              side: MaterialStateProperty.all(BorderSide.none),
                              padding: MaterialStateProperty.all(
                                const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                              ),
                              overlayColor: MaterialStateProperty.all(
                                Colors.transparent,
                              ),
                              foregroundColor:
                                  MaterialStateProperty.resolveWith<Color>((
                                    states,
                                  ) {
                                    if (states.contains(
                                      MaterialState.selected,
                                    )) {
                                      return Colors.black;
                                    }
                                    return Colors.grey;
                                  }),
                              textStyle: MaterialStateProperty.resolveWith<
                                TextStyle
                              >((states) {
                                if (states.contains(MaterialState.selected)) {
                                  return const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  );
                                }
                                return const TextStyle(
                                  fontWeight: FontWeight.normal,
                                );
                              }),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Divider(color: Colors.grey[200], height: 1),
                  ],
                ),
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildListDelegate([
              const SizedBox(height: 20),
              // 난이도 섹션
              _buildSection(
                title: '난이도',
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        SvgPicture.asset(
                          'assets/images/Easier.svg',
                          width: 16,
                          height: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'EASY',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                        const Spacer(),
                        SvgPicture.asset(
                          'assets/images/Harder.svg',
                          width: 16,
                          height: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'HARD',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    _buildDifficultyBar(gym),
                    const SizedBox(height: 16),
                    Text(
                      '테이프 색상이 난이도예요.\n홀드 색상은 난이도와 무관해요.\n동일한 난이도 안에 쉬운 문제와 어려운 문제가 있어요.',
                      style: TextStyle(color: Colors.grey[600], height: 1.5),
                    ),
                  ],
                ),
              ),

              // 운영 섹션
              _buildSection(
                title: '운영',
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (gym.hours != null) ...[
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              SvgPicture.asset(
                                'assets/icons/timeIcon.svg',
                                width: 16,
                                height: 16,
                                color: Colors.grey[600],
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                '운영시간',
                                style: TextStyle(fontSize: 15),
                              ),
                              if (gym.hours!['detail'] != null &&
                                  gym.hours!['detail']!.isNotEmpty) ...[
                                const SizedBox(width: 8),
                                Text(
                                  gym.hours!['detail']!,
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 12),
                          ...[
                            {'day': '월', 'key': 'mon'},
                            {'day': '화', 'key': 'tue'},
                            {'day': '수', 'key': 'wed'},
                            {'day': '목', 'key': 'thu'},
                            {'day': '금', 'key': 'fri'},
                            {'day': '토', 'key': 'sat'},
                            {'day': '일', 'key': 'sun'},
                          ].map((item) {
                            final time = gym.hours![item['key']];
                            final now = DateTime.now();
                            final currentDay =
                                now.weekday - 1; // 0: 월요일, 6: 일요일
                            final isCurrentDay =
                                item['key'] ==
                                [
                                  'mon',
                                  'tue',
                                  'wed',
                                  'thu',
                                  'fri',
                                  'sat',
                                  'sun',
                                ][currentDay];

                            // 시간 비교를 위한 로직
                            bool isOpen = false;
                            if (time != null && time != '휴무') {
                              try {
                                final times = time
                                    .replaceAll(' ', '')
                                    .split('~');
                                if (times.length == 2) {
                                  final openTime = times[0]
                                      .padLeft(5, '0')
                                      .split(':');
                                  final closeTime = times[1]
                                      .padLeft(5, '0')
                                      .split(':');

                                  final currentHour = now.hour;
                                  final currentMinute = now.minute;

                                  final openHour =
                                      int.tryParse(openTime[0]) ?? 0;
                                  final openMinute =
                                      int.tryParse(openTime[1]) ?? 0;
                                  final closeHour =
                                      int.tryParse(closeTime[0]) ?? 0;
                                  final closeMinute =
                                      int.tryParse(closeTime[1]) ?? 0;

                                  final currentTimeInMinutes =
                                      currentHour * 60 + currentMinute;
                                  final openTimeInMinutes =
                                      openHour * 60 + openMinute;
                                  var closeTimeInMinutes =
                                      closeHour * 60 + closeMinute;

                                  // 24시간제로 변환
                                  if (closeTimeInMinutes < openTimeInMinutes) {
                                    closeTimeInMinutes += 24 * 60;
                                  }

                                  isOpen =
                                      currentTimeInMinutes >=
                                          openTimeInMinutes &&
                                      currentTimeInMinutes <=
                                          closeTimeInMinutes;
                                }
                              } catch (e) {
                                print('Error parsing time: $e');
                              }
                            }

                            return Padding(
                              padding: const EdgeInsets.only(
                                left: 24,
                                bottom: 8,
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    item['day']!,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight:
                                          isCurrentDay
                                              ? FontWeight.bold
                                              : FontWeight.normal,
                                      color:
                                          isCurrentDay
                                              ? const Color(0xFF8726E3)
                                              : Colors.black,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    time ?? '휴무',
                                    style: TextStyle(
                                      fontSize: 15,
                                      color:
                                          isCurrentDay && isOpen
                                              ? const Color(0xFF8726E3)
                                              : time == null
                                              ? Colors.red
                                              : Colors.black,
                                      fontWeight:
                                          isCurrentDay && isOpen
                                              ? FontWeight.bold
                                              : FontWeight.normal,
                                    ),
                                  ),
                                  if (isCurrentDay && isOpen) ...[
                                    const SizedBox(width: 4),
                                    Text(
                                      '(영업중)',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            );
                          }).toList(),
                        ],
                      ),
                    ] else
                      Text(
                        '운영시간 정보 없음',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                  ],
                ),
              ),

              // 주소 섹션
              _buildSection(
                title: '주소',
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SvgPicture.asset(
                          'assets/icons/locationIcon.svg',
                          width: 16,
                          height: 16,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [Text(gym.address)],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // 문의 섹션
              _buildSection(
                title: '문의',
                content: Column(
                  children: [
                    _buildContactItem(
                      icon: 'assets/icons/callIcon.svg',
                      text: '010-4372-1116',
                      onTap: () => _launchUrl('tel:010-4372-1116'),
                    ),
                    const SizedBox(height: 12),
                    _buildContactItem(
                      icon: 'assets/icons/instagramIcon.svg',
                      text: '인스타그램',
                      showArrow: true,
                      onTap: () {
                        if (gym.instagramLink != null &&
                            gym.instagramLink!.isNotEmpty) {
                          _launchUrl(gym.instagramLink!);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildContactItem(
                      icon: 'assets/icons/webIcon.svg',
                      text: '네이버',
                      showArrow: true,
                      onTap: () {
                        if (gym.naverMap != null && gym.naverMap!.isNotEmpty) {
                          _launchUrl(gym.naverMap!);
                        } else {
                          print('네이버 링크가 없습니다.');
                        }
                      },
                    ),
                  ],
                ),
              ),

              // 시설 섹션
              _buildSection(
                title: '시설',
                content: Column(
                  children: [
                    _buildFacilityItem(
                      icon: 'assets/icons/parkingIcon.svg',
                      title: '주차장',
                      description: gym.parking ?? '주차장 정보 없음',
                    ),
                    const SizedBox(height: 16),
                    _buildFacilityItem(
                      icon: 'assets/icons/showerIcon.svg',
                      title: _getFacilityText(gym),
                      description: '',
                    ),
                    if (gym.systemBoard != null) ...[
                      const SizedBox(height: 16),
                      _buildFacilityItem(
                        icon: 'assets/icons/trainingIcon.svg',
                        title: _getSystemBoardText(gym),
                        description: '',
                      ),
                    ],
                  ],
                ),
              ),

              // 요금 섹션
              _buildSection(
                title: '요금',
                content: Column(
                  children: [
                    if (gym.fees.isNotEmpty)
                      ...gym.fees.map((fee) {
                        return Column(
                          children: [
                            _buildPriceItem(
                              title: fee['name'] ?? '',
                              price: fee['price'] ?? '',
                              detail: fee['detail'] ?? '',
                            ),
                            if (gym.fees.last != fee)
                              const SizedBox(height: 16),
                          ],
                        );
                      }).toList()
                    else
                      Text(
                        '요금 정보 없음',
                        style: TextStyle(color: Colors.grey[600], fontSize: 14),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 100), // 하단 버튼을 위한 여백
            ]),
          ),
        ],
      ),
      floatingActionButton: SizedBox(
        width: MediaQuery.of(context).size.width - 40, // 양쪽 20px 마진
        child: FloatingActionButton.extended(
          onPressed: showRecordBottomSheet,
          backgroundColor: const Color(0xFF8726E3),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          label: const Text(
            '해당 암장에서 기록하기',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildSection({required String title, required Widget content}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          content,
        ],
      ),
    );
  }

  Widget _buildDifficultyBar(ClimbingGym gym) {
    return Stack(
      children: [
        Container(
          height: 24,
          margin: const EdgeInsets.only(top: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.withOpacity(0.3), width: 1),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Row(
              children:
                  gym.grades.map((grade) {
                    final gradeName = grade['name'].toString();

                    // 훅클라이밍 성수점과 왕십리점의 '별' 난이도 처리
                    if ((gym.name.contains('훅클라이밍 성수점') ||
                            gym.name.contains('훅클라이밍 왕십리점')) &&
                        gradeName == '별') {
                      return Expanded(
                        flex: 100,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // 배경 색상 (노란색)
                            Container(
                              color: Color.fromARGB(255, 255, 255, 255),
                            ), // 별과 동일한 노란색
                            // 별 아이콘
                            SvgPicture.asset(
                              'assets/chips/GradesImage/star.svg',
                              width: 18,
                              height: 18,
                            ),
                          ],
                        ),
                      );
                    }

                    // '검' 난이도는 그냥 검은색으로 채우기
                    if (gradeName == '검') {
                      return Expanded(
                        flex: 100,
                        child: Container(color: Colors.black),
                      );
                    }

                    // 에픽클라임 특수 난이도 처리 (노검, 초검, 파검, 빨검)
                    if (gradeName.contains('검') && gradeName != '검') {
                      Color backgroundColor = switch (gradeName) {
                        '노검' => Colors.yellow,
                        '초검' => Color(0xFF008000), // 진한 초록색
                        '파검' => Color(0xFF4FB3E8), // 하늘색/파랑색
                        '빨검' => Colors.red,
                        _ => Colors.grey,
                      };

                      // 색상 배경에 중앙 검은 점 표시
                      return Expanded(
                        flex: 100,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // 배경 색상
                            Container(color: backgroundColor),
                            // 중앙 검은 점
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: Colors.black,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    // 일반 난이도 처리
                    return _buildColorBar(
                      ColorConstants.getDifficultyColor(gradeName),
                      1,
                    );
                  }).toList(),
            ),
          ),
        ),
        if (gym.name.contains('더클라임 B'))
          Positioned.fill(
            child: Row(
              children: List.generate(9, (index) {
                return Expanded(
                  child: Center(
                    child: Text(
                      'B${index + 1}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
      ],
    );
  }

  Widget _buildColorBar(Color color, double flex) {
    return Expanded(flex: (flex * 100).toInt(), child: Container(color: color));
  }

  Widget _buildContactItem({
    required String icon,
    required String text,
    bool showArrow = false,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          SvgPicture.asset(
            icon,
            width: 16,
            height: 16,
            color: Colors.grey[600],
          ),
          const SizedBox(width: 8),
          Text(text, style: const TextStyle(fontSize: 15)),
          if (showArrow) ...[
            const SizedBox(width: 4),
            SvgPicture.asset(
              'assets/icons/LinkIcon.svg',
              width: 12,
              height: 12,
              color: Colors.grey[400],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFacilityItem({
    required String icon,
    required String title,
    required String description,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SvgPicture.asset(icon, width: 16, height: 16, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 15)),
              if (description.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                    height: 1.5,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPriceItem({
    required String title,
    required String price,
    required String detail,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: const TextStyle(fontSize: 15)),
            Text(
              price,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        if (detail.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(detail, style: TextStyle(fontSize: 14, color: Colors.grey[600])),
        ],
      ],
    );
  }

  Widget _buildProfileSection(ClimbingGym gym) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: ClipOval(
              child:
                  gym.profileImageUrl != null
                      ? Image.network(
                        gym.profileImageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Center(
                            child: Icon(
                              Icons.landscape,
                              size: 30,
                              color: Colors.grey,
                            ),
                          );
                        },
                      )
                      : const Center(
                        child: Icon(
                          Icons.landscape,
                          size: 30,
                          color: Colors.grey,
                        ),
                      ),
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                gym.formattedLocation?.split(' ').take(2).join(' ') ?? '',
                style: TextStyle(color: Colors.grey[600], fontSize: 14),
              ),
              const SizedBox(height: 4),
              Text(
                gym.name,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _getFacilityText(ClimbingGym gym) {
    final hasShower = gym.shower ?? false;
    final hasFootWasher = gym.footWasher ?? false;

    if (hasShower && hasFootWasher) {
      return '샤워실 · 세족실';
    } else if (hasShower) {
      return '샤워실';
    } else if (hasFootWasher) {
      return '세족실';
    }
    return '';
  }

  String _getSystemBoardText(ClimbingGym gym) {
    if (gym.systemBoard == null) return '';

    List<String> boards = [];
    if (gym.systemBoard!['kilter'] == true) boards.add('킬터보드');
    if (gym.systemBoard!['moon'] == true) boards.add('문보드');
    if (gym.systemBoard!['spray'] == true) boards.add('스프레이 월');

    if (boards.isEmpty) return '시스템 보드';
    return boards.join(' · ');
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverAppBarDelegate({
    required this.minHeight,
    required this.maxHeight,
    required this.child,
  });

  final double minHeight;
  final double maxHeight;
  final Widget child;

  @override
  double get minExtent => minHeight;

  @override
  double get maxExtent => maxHeight;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return SizedBox.expand(child: child);
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return maxHeight != oldDelegate.maxHeight ||
        minHeight != oldDelegate.minHeight ||
        child != oldDelegate.child;
  }
}

// 대각선으로 색상을 구분하는 CustomPainter
class DiagonalColorPainter extends CustomPainter {
  final Color colorBottomLeft;
  final Color colorTopRight;

  DiagonalColorPainter({
    required this.colorBottomLeft,
    required this.colorTopRight,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 좌측 하단 삼각형 (메인 색상)
    final paint1 = Paint()..color = colorBottomLeft;
    final path1 =
        Path()
          ..moveTo(0, 0)
          ..lineTo(0, size.height)
          ..lineTo(size.width, size.height)
          ..close();

    // 우측 상단 삼각형 (검은색)
    final paint2 = Paint()..color = colorTopRight;
    final path2 =
        Path()
          ..moveTo(0, 0)
          ..lineTo(size.width, 0)
          ..lineTo(size.width, size.height)
          ..close();

    canvas.drawPath(path1, paint1);
    canvas.drawPath(path2, paint2);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
