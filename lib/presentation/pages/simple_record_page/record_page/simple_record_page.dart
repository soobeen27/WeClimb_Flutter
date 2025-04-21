import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weclimb_revive/presentation/providers/gyms_provider.dart';

import 'package:weclimb_revive/presentation/pages/daily_record_page/widgets/daily_record_gym_profile.dart';
import 'package:weclimb_revive/presentation/pages/simple_record_page/record_page/widgets/record_detail.dart';
import 'package:weclimb_revive/presentation/providers/current_recording_provider.dart';
import 'package:weclimb_revive/presentation/widgets/custom_dialog.dart';

class SimpleRecordPage extends ConsumerStatefulWidget {
  const SimpleRecordPage({super.key, required this.gymName});

  final String gymName;

  @override
  ConsumerState<SimpleRecordPage> createState() => _SimpleRecordPageState();
}

class _SimpleRecordPageState extends ConsumerState<SimpleRecordPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(currentRecordingProvider.notifier).init();
      ref.read(currentRecordingProvider.notifier).setGym(widget.gymName);
    });
  }

  @override
  Widget build(BuildContext context) {
    final gymsAsync = ref.watch(gymsProvider);

    return gymsAsync.when(
      data: (gyms) {
        try {
          final gym = gyms.firstWhere((g) => g.name == widget.gymName);
          return WillPopScope(
            onWillPop: () async {
              showDialog(
                context: context,
                builder:
                    (context) => customDialog(
                      '저장하지 않고 종료할까요?',
                      '지금까지의 기록을 저장하지 않고 종료합니다.',
                      '종료하기',
                      '계속하기',
                      (bool value) {
                        if (value) {
                          ref.read(currentRecordingProvider.notifier).init();
                          Navigator.of(context).pop();
                        }
                      },
                      context,
                    ),
              );
              return false;
            },
            child: Scaffold(
              appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
              body: Column(
                children: [
                  Divider(color: Colors.grey[200], height: 1),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: DailyRecordGymProfile(
                      gymName: gym.name,
                      gymAddress: gym.formattedLocation,
                      gymProfileUrl: gym.profileImageUrl ?? "",
                    ),
                  ),
                  Divider(color: Colors.grey[200], height: 1),
                  Expanded(child: RecordDetail(gym: gym)),
                ],
              ),
            ),
          );
        } catch (e) {
          return const Scaffold(body: Center(child: Text('암장을 찾을 수 없습니다.')));
        }
      },
      loading:
          () =>
              const Scaffold(body: Center(child: CircularProgressIndicator())),
      error:
          (error, stack) =>
              Scaffold(body: Center(child: Text('Error: $error'))),
    );
  }
}
