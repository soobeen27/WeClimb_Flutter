import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:weclimb_revive/core/constants/app_constants.dart';
import 'package:weclimb_revive/presentation/providers/user_provider.dart';
import 'package:weclimb_revive/presentation/providers/gyms_provider.dart';
import 'package:weclimb_revive/domain/entity/climbing_gym.dart';

class GymItem {
  final String name;
  final String? imageUrl;

  GymItem(this.name, this.imageUrl);
}

class FavouriteGymsGrid extends ConsumerWidget {
  final List<GymItem> gyms;

  const FavouriteGymsGrid({super.key, required this.gyms});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void removeFavouriteGymDialog(String gymName) {
      showDialog(
        context: context,
        builder:
            (context) => AlertDialog(
              title: Text('즐겨찾기 관리'),
              content: Text('$gymName을 즐겨찾기에서 삭제하시겠습니까?'),
              backgroundColor: Colors.white,
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    ref.read(userProvider.notifier).removeFavoriteGym(gymName);
                  },
                  child: Text(
                    '삭제',
                    style: TextStyle(color: const Color(0xFF8726E3)),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: Text('취소', style: TextStyle(color: Colors.black)),
                ),
              ],
            ),
      );
    }

    void navigateToGymDetail(String gymName) {
      final gyms = ref.read(gymsProvider).value;
      if (gyms != null) {
        final gym = gyms.firstWhere((g) => g.name == gymName);
        Navigator.pushNamed(
          context,
          '/gym_detail',
          arguments: gym,
        );
      }
    }

    return Padding(
      padding: const EdgeInsets.all(12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final itemWidth = constraints.maxWidth / 6;

          return Wrap(
            spacing: 12,
            runSpacing: 20,
            children:
                gyms.map((gym) {
                  return SizedBox(
                    width: itemWidth,
                    child: GestureDetector(
                      onTap: () {
                        if (gym.imageUrl == null) {
                          // 암장 추가 페이지로 이동
                          Navigator.pushNamed(
                            context,
                            '/gym_favourite',
                          );
                        } else {
                          // 암장 상세 페이지로 이동
                          navigateToGymDetail(gym.name);
                        }
                      },
                      child: Column(
                        children: [
                          AspectRatio(
                            aspectRatio: 1,
                            child:
                                gym.imageUrl == null
                                    ? GestureDetector(
                                      onTap: () {
                                        Navigator.pushNamed(
                                          context,
                                          '/gym_favourite',
                                        );
                                      },
                                      child: Container(
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.grey,
                                            width: 1,
                                          ),
                                        ),
                                        child: Center(
                                          child: Icon(
                                            Icons.add,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ),
                                    )
                                    : GestureDetector(
                                      onTap: () {
                                        navigateToGymDetail(gym.name);
                                      },
                                      onLongPress: () {
                                        removeFavouriteGymDialog(gym.name);
                                      },
                                      child: ClipOval(
                                        child: CachedNetworkImage(
                                          imageUrl: gym.imageUrl!,
                                          fit: BoxFit.cover,
                                          placeholder:
                                              (context, url) => Center(
                                                child:
                                                    CircularProgressIndicator(),
                                              ),
                                          errorWidget:
                                              (context, url, error) =>
                                                  Icon(Icons.error),
                                        ),
                                      ),
                                    ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            gym.name,
                            style: TextStyle(color: Colors.grey[700]),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
          );
        },
      ),
    );
  }
}
