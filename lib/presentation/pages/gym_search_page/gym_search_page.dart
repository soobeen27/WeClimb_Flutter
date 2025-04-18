import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:weclimb_revive/domain/entity/climbing_gym.dart';
import 'package:weclimb_revive/presentation/pages/camera_page/camera_screen.dart';
import 'package:weclimb_revive/presentation/providers/providers.dart';
import 'package:weclimb_revive/presentation/pages/gym_search_page/widgets/gym_favourite_button.dart';
import 'package:weclimb_revive/presentation/pages/gym_search_page/gym_search_view_model.dart';
import 'package:weclimb_revive/presentation/providers/user_provider.dart';
import 'package:weclimb_revive/presentation/pages/simple_record_page/record_page/simple_record_page.dart';
import 'package:weclimb_revive/presentation/providers/current_recording_provider.dart';

enum GymSearchType { search, camera, favourite, homeGym, record }

class GymSearchPage extends ConsumerStatefulWidget {
  final GymSearchType searchType;

  const GymSearchPage({super.key, required this.searchType});

  @override
  ConsumerState<GymSearchPage> createState() => _GymSearchPageState();
}

class _GymSearchPageState extends ConsumerState<GymSearchPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _navigateToCameraPage(ClimbingGym gym) {
    // 검색창 포커스 해제
    FocusScope.of(context).unfocus();
    //카메라 스크린 이동 로직
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => CameraPage(selectedGym: gym)),
    );
  }

  void _navigateToGymPage(ClimbingGym gym) {
    Navigator.pushNamed(context, '/gym_detail', arguments: gym);
  }

  void _navigateToSimpleRecordPage(ClimbingGym gym) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SimpleRecordPage(gymName: gym.name),
      ),
    ).then((value) {
      ref.read(currentRecordingProvider.notifier).init();
    });
  }

  void _cellTap(ClimbingGym gym) {
    switch (widget.searchType) {
      case GymSearchType.camera:
        _navigateToCameraPage(gym);
        break;
      case GymSearchType.favourite:
        _navigateToGymPage(gym);
        break;
      case GymSearchType.search:
        _navigateToGymPage(gym);
        break;
      case GymSearchType.homeGym:
        break;
      case GymSearchType.record:
        _navigateToSimpleRecordPage(gym);
        break;
      default:
        break;
    }
  }

  void setHomeGymDialog(String gymName, {void Function()? completionHandler}) {
    final currentHomeGym = ref.watch(userProvider).value?.homeGym;
    if (currentHomeGym == gymName) {
      return;
    }
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('홈짐 설정'),
            content:
                currentHomeGym == null
                    ? Text('$gymName을 홈짐으로 설정하시겠습니까?.')
                    : Text('$gymName으로 홈짐을 변경하시겠습니까?'),
            backgroundColor: Colors.white,
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  ref.read(userProvider.notifier).setHomeGym(gymName);
                  completionHandler?.call();
                },
                child: Text(
                  '확인',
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          padding: EdgeInsets.only(left: 4.0, right: 16.0),
          child: TextField(
            onChanged: (query) {
              ref.read(gymSearchViewModel.notifier).setSearchQuery(query);
            },
            controller: _searchController,
            decoration: InputDecoration(
              hintText: '검색어를 입력해 주세요.',
              hintStyle: TextStyle(color: Colors.grey[500]),
              prefixIcon: Icon(
                Icons.search,
                color: const Color.fromARGB(255, 7, 3, 3),
              ),
              suffixIcon: IconButton(
                icon: Icon(Icons.close, color: Colors.grey[500]),
                onPressed: () => _searchController.clear(),
              ),
              contentPadding: EdgeInsets.symmetric(
                vertical: 8.0,
                horizontal: 12.0,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.0),
                borderSide: BorderSide(color: Colors.black),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.0),
                borderSide: BorderSide(color: Colors.black),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.0),
                borderSide: BorderSide(color: Colors.black),
              ),
            ),
          ),
        ),
        backgroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Consumer(
                builder: (context, ref, child) {
                  final gymsState = ref.watch(gymSearchViewModel);

                  return gymsState.when(
                    data:
                        (gyms) =>
                            gyms.filteredGyms.isEmpty
                                ? const Center(child: Text('검색 결과가 없습니다.'))
                                : ListView.builder(
                                  itemCount: gyms.filteredGyms.length,
                                  itemBuilder: (context, index) {
                                    final gym = gyms.filteredGyms[index];
                                    return ListTile(
                                      leading: GymProfileImage(gym: gym),
                                      title: Text(gym.name),
                                      subtitle: Text(gym.formattedLocation),
                                      onTap: switch (widget.searchType) {
                                        GymSearchType.favourite => null,
                                        GymSearchType.homeGym => () {
                                          setHomeGymDialog(
                                            gym.name,
                                            completionHandler: () {
                                              Navigator.pop(context);
                                            },
                                          );
                                        },
                                        _ => () => _cellTap(gym),
                                      },
                                      trailing:
                                          widget.searchType ==
                                                  GymSearchType.favourite
                                              ? GymFavouriteButton(
                                                gymName: gym.name,
                                              )
                                              : null,
                                    );
                                  },
                                ),
                    loading:
                        () => const Center(child: CircularProgressIndicator()),
                    error:
                        (error, stack) =>
                            Center(child: Text('오류가 발생했습니다: $error')),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class GymProfileImage extends StatelessWidget {
  final ClimbingGym gym;

  const GymProfileImage({super.key, required this.gym});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      backgroundColor: Colors.grey[200],
      child:
          gym.profileImageUrl != null
              ? ClipOval(
                child: CachedNetworkImage(
                  imageUrl: gym.profileImageUrl!,
                  width: 40,
                  height: 40,
                  fit: BoxFit.cover,
                  placeholder:
                      (context, url) => const Center(
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                  errorWidget: (context, url, error) {
                    print('이미지 로드 실패 - ${gym.name}: $error');
                    return _buildFallbackAvatar();
                  },
                ),
              )
              : _buildFallbackAvatar(),
    );
  }

  Widget _buildFallbackAvatar() {
    return Text(
      gym.name.characters.first,
      style: const TextStyle(color: Colors.black),
    );
  }
}
