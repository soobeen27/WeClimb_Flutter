import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:weclimbRevive/presentation/pages/home_page/widgets/home_banner.dart';
import 'package:weclimbRevive/domain/entity/banner.dart' as banner;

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

    return Scaffold(
      body: SafeArea(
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
                ],
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () {
                  print('tap');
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
                        '찾고 싶은 압장이나 유저 검색',
                        style: TextStyle(color: Colors.grey[500], fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),
              HomeBanner(banners: dummyBanners),
            ],
          ),
        ),
      ),
    );
  }
}
