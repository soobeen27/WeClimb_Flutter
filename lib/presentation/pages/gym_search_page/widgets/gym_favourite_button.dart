import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:weclimb_revive/presentation/providers/user_provider.dart';
import 'package:weclimb_revive/presentation/widgets/custom_snack_message_widget.dart';

class GymFavouriteButton extends ConsumerStatefulWidget {
  final String gymName;

  const GymFavouriteButton({super.key, required this.gymName});

  @override
  ConsumerState<GymFavouriteButton> createState() => _GymFavouriteButtonState();
}

class _GymFavouriteButtonState extends ConsumerState<GymFavouriteButton> {
  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) {
        final userAsync = ref.watch(userProvider);

        return userAsync.when(
          data: (user) {
            final isFavourite =
                user?.favoriteGyms?.contains(widget.gymName) ?? false;

            return IconButton(
              icon: SvgPicture.asset(
                isFavourite
                    ? 'assets/icons/bookmarkIcon.fill.svg'
                    : 'assets/icons/bookmarkIcon.svg',
                width: 20,
                height: 20,
                color: isFavourite ? const Color(0xFF8726E3) : Colors.grey,
              ),
              onPressed: () {
                if (user == null) return;

                if (isFavourite) {
                  ref
                      .read(userProvider.notifier)
                      .removeFavoriteGym(widget.gymName);
                } else {
                  final user = ref.watch(userProvider);
                  if ((user.value?.favoriteGyms?.length ?? 0) >= 10) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      customSnackMessageWidget(
                        context,
                        '즐겨찾기는 최대 10개까지 등록할 수 있어요',
                      ),
                    );
                    return;
                  }
                  ref
                      .read(userProvider.notifier)
                      .addFavoriteGym(widget.gymName);
                }
              },
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            );
          },
          loading:
              () => const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
          error:
              (error, stack) => const SizedBox(
                width: 20,
                height: 20,
                child: Icon(Icons.error_outline, size: 20),
              ),
        );
      },
    );
  }
}
