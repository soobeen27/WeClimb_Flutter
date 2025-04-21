import 'package:flutter/material.dart';
import 'package:weclimb_revive/presentation/pages/user_page/model/record_problem.dart';
import 'package:weclimb_revive/presentation/pages/user_sum_gym_page/widgets/user_sum_gym_profile.dart';
import 'package:weclimb_revive/domain/entity/boulder_problem.dart';
import 'package:weclimb_revive/presentation/pages/user_page/widgets/grade_item.dart';
import 'package:weclimb_revive/presentation/pages/user_page/widgets/record_list_item.dart';
import 'package:weclimb_revive/presentation/pages/daily_record_page/daily_record_page.dart';

class UserSumGymPage extends StatefulWidget {
  const UserSumGymPage({super.key, required this.recordProblem});

  final RecordProblem recordProblem;

  @override
  State<UserSumGymPage> createState() => _UserSumGymPageState();
}

class _UserSumGymPageState extends State<UserSumGymPage> {
  late List<RecordProblem> _dailyProblems;

  @override
  void initState() {
    super.initState();
    _dailyProblems = createDailyProblems();
  }

  List<GradeItem> createGradeItems(List<BoulderProblem> problems) {
    final gradeCount = <String, int>{};
    for (var problem in problems) {
      gradeCount[problem.grade] = (gradeCount[problem.grade] ?? 0) + 1;
    }
    return gradeCount.entries
        .map((e) => GradeItem(difficulty: e.key, count: e.value))
        .toList();
  }

  List<RecordProblem> createDailyProblems() {
    final groupedByDate = <DateTime, List<BoulderProblem>>{};

    for (var problem in widget.recordProblem.boulderProblems) {
      final date = DateTime(
        problem.date.year,
        problem.date.month,
        problem.date.day,
      );

      groupedByDate.putIfAbsent(date, () => []);
      groupedByDate[date]!.add(problem);
    }

    return groupedByDate.values
        .map(
          (problems) => RecordProblem(
            gymName: widget.recordProblem.gymName,
            gym: widget.recordProblem.gym,
            visit: problems.length,
            tryTimes: problems.fold<int>(
              0,
              (sum, problem) => sum + problem.tryTimes,
            ),
            done: problems.fold<int>(
              0,
              (sum, problem) => sum + (problem.finish ? 1 : 0),
            ),
            date: problems.first.date,
            gradeItems: createGradeItems(problems),
            boulderProblems: problems,
          ),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
      body: Column(
        children: [
          UserSumGymProfile(
            gymProfileUrl: widget.recordProblem.gym.profileImageUrl ?? '',
            gymName: widget.recordProblem.gymName,
            visitCount: _dailyProblems.length,
            finishCount: widget.recordProblem.done ?? 0,
            gradeItems: widget.recordProblem.gradeItems,
          ),
          const SizedBox(height: 16),
          Divider(height: 1, color: Colors.grey[200]),
          Expanded(
            child: Container(
              color: Colors.grey[100],
              child: ListView.builder(
                itemCount: _dailyProblems.length,
                padding: EdgeInsets.only(left: 16, right: 16),
                itemBuilder:
                    (context, index) => GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (context) => DailyRecordPage(
                                  recordProblem: _dailyProblems[index],
                                ),
                          ),
                        );
                      },
                      child: RecordListItem(
                        gymName: _dailyProblems[index].gymName,
                        tryTimes: _dailyProblems[index].tryTimes ?? 0,
                        completeCount: _dailyProblems[index].done ?? 0,
                        gradeItems: _dailyProblems[index].gradeItems,
                        date: _dailyProblems[index].date ?? DateTime.now(),
                        gymProfileUrl:
                            _dailyProblems[index].gym.profileImageUrl ?? '',
                        pass: false,
                      ),
                    ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
