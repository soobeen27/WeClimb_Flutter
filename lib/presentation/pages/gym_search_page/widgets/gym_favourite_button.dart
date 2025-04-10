import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:weclimb_revive/presentation/providers/user_provider.dart';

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
                color: isFavourite ? Colors.deepPurpleAccent : Colors.grey,
              ),
              onPressed: () {
                if (user == null) return;

                if (isFavourite) {
                  ref
                      .read(userProvider.notifier)
                      .removeFavoriteGym(widget.gymName);
                } else {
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
