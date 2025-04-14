import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weclimb_revive/presentation/providers/gyms_provider.dart';

class SimpleRecordPage extends ConsumerStatefulWidget {
  const SimpleRecordPage({super.key, required this.gymName});

  final String gymName;

  @override
  ConsumerState<SimpleRecordPage> createState() => _SimpleRecordPageState();
}

class _SimpleRecordPageState extends ConsumerState<SimpleRecordPage> {
  @override
  Widget build(BuildContext context) {
    final gymsAsync = ref.watch(gymsProvider);
    return gymsAsync.when(
      data: (gyms) {
        try {
          final gym = gyms.firstWhere((g) => g.name == widget.gymName);
          return Scaffold(body: Column(children: [Text(gym.name)]));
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
