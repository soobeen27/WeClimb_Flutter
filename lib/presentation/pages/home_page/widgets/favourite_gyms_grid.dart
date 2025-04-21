import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:weclimb_revive/core/constants/app_constants.dart';
import 'package:weclimb_revive/presentation/providers/user_provider.dart';
import 'package:weclimb_revive/presentation/providers/gyms_provider.dart';
import 'package:weclimb_revive/presentation/widgets/custom_dialog.dart';
import 'package:weclimb_revive/presentation/widgets/custom_snack_message_widget.dart';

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
            (context) => customDialog(
              '즐겨찾기 관리',
              '$gymName을 즐겨찾기에서 삭제하시겠습니까?',
              '삭제',
              '취소',
              (value) {
                if (value) {
                  ref.read(userProvider.notifier).removeFavoriteGym(gymName);
                }
              },
              context,
            ),
      );
    }

    void navigateToGymDetail(String gymName) {
      final gyms = ref.read(gymsProvider).value;
      if (gyms != null) {
        final gym = gyms.firstWhere((g) => g.name == gymName);
        Navigator.pushNamed(context, '/gym_detail', arguments: gym);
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
                          final user = ref.watch(userProvider);
                          if ((user.value?.favoriteGyms?.length ?? 0) >= 10) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              customSnackMessageWidget(
                                context,
                                '즐겨찾기는 최대 10개까지 등록할 수 있어요',
                              ),
                            );
                            return;
                          } else {
                            Navigator.pushNamed(context, '/gym_favourite');
                          }
                        } else {
                          navigateToGymDetail(gym.name);
                        }
                      },
                      child: Column(
                        children: [
                          AspectRatio(
                            aspectRatio: 1,
                            child:
                                gym.imageUrl == null
                                    ? Container(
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
