import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:weclimb_revive/presentation/pages/user_page/widgets/user_profile.dart';
import 'package:weclimb_revive/presentation/pages/user_page/widgets/record_list.dart';
import 'package:weclimb_revive/presentation/widgets/floating_action_button.dart';
import 'package:weclimb_revive/presentation/widgets/record_type_bottom_sheet.dart';
import 'package:weclimb_revive/presentation/pages/user_page/widgets/sum_list.dart';
import 'package:weclimb_revive/presentation/pages/user_page/user_viewmodel.dart';

final selectedSegmentProvider = StateProvider<int>((ref) => 0);

class UserPage extends ConsumerWidget with RouteAware {
  const UserPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vm = ref.watch(userViewModelProvider);

    return vm.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(child: Text('Error: $error')),
      data:
          (userState) => Scaffold(
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              actions: [
                IconButton(
                  icon: Icon(Icons.settings, color: Colors.black),
                  onPressed: () {
                    Navigator.pushNamedAndRemoveUntil(context, '/preferences', (route) => false);
                  },
                ),
              ],
            ),
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                UserProfile(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SegmentedButton<int>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment<int>(
                        value: 0,
                        label: Text('요약', style: TextStyle(fontSize: 16)),
                      ),
                      ButtonSegment<int>(
                        value: 1,
                        label: Text('기록', style: TextStyle(fontSize: 16)),
                      ),
                      ButtonSegment<int>(
                        value: 2,
                        label: Text('패스', style: TextStyle(fontSize: 16)),
                      ),
                    ],
                    selected: {ref.watch(selectedSegmentProvider)},
                    onSelectionChanged: (Set<int> newSelection) {
                      ref.read(selectedSegmentProvider.notifier).state =
                          newSelection.first;
                    },
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.all(
                        Colors.transparent,
                      ),
                      side: WidgetStateProperty.all(BorderSide.none),
                      padding: WidgetStateProperty.all(
                        EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                      ),
                      overlayColor: WidgetStateProperty.all(Colors.transparent),
                      foregroundColor: WidgetStateProperty.resolveWith<Color>((
                        states,
                      ) {
                        if (states.contains(MaterialState.selected)) {
                          return Colors.black;
                        }
                        return Colors.grey;
                      }),
                      textStyle: WidgetStateProperty.resolveWith<TextStyle>((
                        states,
                      ) {
                        if (states.contains(MaterialState.selected)) {
                          return TextStyle(fontWeight: FontWeight.bold);
                        }
                        return TextStyle(fontWeight: FontWeight.normal);
                      }),
                    ),
                  ),
                ),
                Divider(color: Colors.grey[200]),
                Expanded(
                  child: IndexedStack(
                    index: ref.watch(selectedSegmentProvider),
                    children: [
                      Center(
                        child: SumList(
                          sumProblems: userState.sumProblems,
                          selectedDate: (date) {
                            ref
                                .read(userViewModelProvider.notifier)
                                .updateSumProblems(date);
                          },
                        ),
                      ),
                      Center(
                        child: RecordList(
                          recordProblems: userState.recordProblems,
                          pass: false,
                        ),
                      ),
                      Center(
                        child: RecordList(
                          recordProblems: userState.passProblems,
                          pass: true,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
            floatingActionButton:
                ref.watch(selectedSegmentProvider) != 2
                    ? CustomFloatingActionButton(
                      onPressed: () {
                        showModalBottomSheet(
                          context: context,
                          backgroundColor: Colors.transparent,
                          isScrollControlled: true,
                          useSafeArea: true,
                          barrierColor: Colors.black.withOpacity(0.5),
                          constraints: BoxConstraints(
                            maxHeight:
                                MediaQuery.of(context).size.height * 0.95,
                          ),
                          builder:
                              (context) => Container(
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(20),
                                  ),
                                ),
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    bottom:
                                        MediaQuery.of(
                                          context,
                                        ).viewInsets.bottom +
                                        MediaQuery.of(context).padding.bottom,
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
                    )
                    : null,
          ),
    );
  }
}
