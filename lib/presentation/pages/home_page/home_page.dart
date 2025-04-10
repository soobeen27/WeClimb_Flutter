import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:weclimb_revive/presentation/pages/home_page/widgets/home_banner.dart';
import 'package:weclimb_revive/presentation/pages/home_page/widgets/favourite_gyms_grid.dart';
import 'package:weclimb_revive/domain/entity/banner.dart' as banner;
import 'package:weclimb_revive/presentation/widgets/floating_action_button.dart';
import 'package:weclimb_revive/presentation/widgets/record_type_bottom_sheet.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    // 더미 데이터 생성
    final List<banner.Banner> dummyBanners = [
      banner.Banner(
        id: '1',
        imageUrl:
            'https://firebasestorage.googleapis.com/v0/b/weclimbrevive.firebasestorage.app/o/climbingGymProfileImage%2F9climbing_gym.jpg?alt=media&token=7584dc5d-8a27-40c9-9c15-6291f6627543',
        linkUrl: 'https://example.com/1',
        isHidden: false,
        startDate: Timestamp.now(),
        endDate: Timestamp.now(),
        company: 'company1',
        description: 'description1',
        order: 1,
      ),
      banner.Banner(
        id: '2',
        imageUrl:
            'https://firebasestorage.googleapis.com/v0/b/weclimbrevive.firebasestorage.app/o/climbingGymProfileImage%2F9climbing_gym.jpg?alt=media&token=7584dc5d-8a27-40c9-9c15-6291f6627543',
        linkUrl: 'https://example.com/1',
        isHidden: false,
        startDate: Timestamp.now(),
        endDate: Timestamp.now(),
        company: 'company1',
        description: 'description1',
        order: 1,
      ),
    ];
    final List<GymItem> dummyGyms = [
      GymItem(
        '볼더프렌즈',
        'https://firebasestorage.googleapis.com/v0/b/weclimbrevive.firebasestorage.app/o/climbingGymProfileImage%2Fnewbeeclimbing.jpg?alt=media&token=27a74aac-f0d3-436b-9abc-a1b926e7c430',
      ),
      GymItem(
        '웨이브락 남천',
        'https://firebasestorage.googleapis.com/v0/b/weclimbrevive.firebasestorage.app/o/climbingGymProfileImage%2Fdaeguclimb.jpg?alt=media&token=af5b3aaa-713f-4a21-9d4e-3e7007647538',
      ),
      GymItem(
        '클라임존',
        'https://firebasestorage.googleapis.com/v0/b/weclimbrevive.firebasestorage.app/o/climbingGymProfileImage%2Fdaeguclimb.jpg?alt=media&token=af5b3aaa-713f-4a21-9d4e-3e7007647538',
      ),
      GymItem(
        '더클라임',
        'https://firebasestorage.googleapis.com/v0/b/weclimbrevive.firebasestorage.app/o/climbingGymProfileImage%2Fdaeguclimb.jpg?alt=media&token=af5b3aaa-713f-4a21-9d4e-3e7007647538',
      ),
      GymItem(
        '더클라임',
        'https://firebasestorage.googleapis.com/v0/b/weclimbrevive.firebasestorage.app/o/climbingGymProfileImage%2Fdaeguclimb.jpg?alt=media&token=af5b3aaa-713f-4a21-9d4e-3e7007647538',
      ),
      GymItem(
        '더클라임',
        'https://firebasestorage.googleapis.com/v0/b/weclimbrevive.firebasestorage.app/o/climbingGymProfileImage%2Fdaeguclimb.jpg?alt=media&token=af5b3aaa-713f-4a21-9d4e-3e7007647538',
      ),
      GymItem(
        '더클라임',
        'https://firebasestorage.googleapis.com/v0/b/weclimbrevive.firebasestorage.app/o/climbingGymProfileImage%2Fdaeguclimb.jpg?alt=media&token=af5b3aaa-713f-4a21-9d4e-3e7007647538',
      ),
      GymItem(
        '더클라임',
        'https://firebasestorage.googleapis.com/v0/b/weclimbrevive.firebasestorage.app/o/climbingGymProfileImage%2Fdaeguclimb.jpg?alt=media&token=af5b3aaa-713f-4a21-9d4e-3e7007647538',
      ),
      GymItem(
        '볼더프렌즈',
        'https://firebasestorage.googleapis.com/v0/b/weclimbrevive.firebasestorage.app/o/climbingGymProfileImage%2Fnewbeeclimbing.jpg?alt=media&token=27a74aac-f0d3-436b-9abc-a1b926e7c430',
      ),

      GymItem('암장 추가', null),
    ];

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          // 전체 스크롤!
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Image.asset('assets/images/appIcon.png', height: 36),
                    const SizedBox(width: 8),
                    SvgPicture.asset('assets/images/typo.svg', height: 18),
                    const Spacer(),
                    // CircleAvatar(child: Icon(Icons.person)),
                    IconButton(
                      onPressed: () => {Navigator.pushNamed(context, '/user')},
                      icon: Icon(Icons.person),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: () {
                    Navigator.pushNamed(context, '/search');
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.search, color: Colors.grey[500]),
                        const SizedBox(width: 12),
                        Text(
                          '찾고 싶은 암장이나 유저 검색',
                          style: TextStyle(
                            color: Colors.grey[500],
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                HomeBanner(banners: dummyBanners),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Text(
                      '즐겨찾기',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Spacer(),
                    Text(
                      '관리',
                      style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                    ),
                  ],
                ),
                Text('최대 10개까지 등록할 수 있어요', style: TextStyle(fontSize: 10)),
                const SizedBox(height: 8),
                FavouriteGymsGrid(gyms: dummyGyms),
              ],
            ),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: CustomFloatingActionButton(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            backgroundColor: Colors.transparent,
            //바텀시트 관련 수정
            isScrollControlled: true,
            useSafeArea: true,
            barrierColor: Colors.black.withOpacity(0.5),
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.95,
            ),
            builder: (context) => Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom + MediaQuery.of(context).padding.bottom,
                ),
                child: const RecordTypeBottomSheet(),
              ),
            ),
          );
        },
        backgroundColor: const Color(0xFF8726E3),
        textColor: Colors.white,
        height: 56.0,
        elevation: 4.0,
      ),
    );
  }
}
