import 'package:weclimb_revive/core/dicontainer/dicontainer.dart';
import 'package:weclimb_revive/domain/entity/user.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

class _UserNotifier extends AsyncNotifier<User> {
  @override
  Future<User> build() async {
    return User(
      marketingAggrement: false,
      userName: '수빈',
      uid: '1234567890',
      userRole: 'user',
      lastModified: DateTime.now(),
      creationDate: DateTime.now(),
      height: 180,
      armReach: 180,
      profileImageUrl:
          'https://firebasestorage.googleapis.com/v0/b/weclimbrevive.firebasestorage.app/o/climbingGymProfileImage%2Fstudioboulder.jpeg?alt=media&token=7efbb88c-af1e-4e66-beb5-591d973f06b1',
      homeGym: '웨이브락 남천',
    );
  }
}

final userProvider = AsyncNotifierProvider<_UserNotifier, User>(
  _UserNotifier.new,
);
