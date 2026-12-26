import 'package:flutter/material.dart';

import '../../../shared/widgets/app_card.dart';

import '../../schedule/dialogs/schedule_dialog.dart';
import '../../schedule/models/schedule_data.dart';
import '../../schedule/services/schedule_storage.dart';
import '../../schedule/widgets/next_schedule_view.dart';

class ScheduleCard extends StatefulWidget {
  final VoidCallback onScheduleTap;

  const ScheduleCard({
    super.key,
    required this.onScheduleTap,
  });

  @override
  State<ScheduleCard> createState() =>
      _ScheduleCardState();
}

class _ScheduleCardState
    extends State<ScheduleCard> {
  final _storage =
      ScheduleStorage();

  List<ScheduleData> _schedules = [];

  @override
  void initState() {
    super.initState();

    _loadSchedules();
  }

  Future<void> _loadSchedules() async {
    final schedules =
        await _storage.load();

    if (!mounted) return;

    setState(() {
      _schedules = schedules;
      _sortSchedules();
    });
  }

  Future<void> _addSchedule() async {
    final schedule =
        await showScheduleDialog(
      context: context,
    );

    if (schedule == null) return;

    setState(() {
      _schedules.add(schedule);
      _sortSchedules();
    });

    await _storage.save(_schedules);
  }

  void _sortSchedules() {
    _schedules.sort(
      (a, b) =>
          a.startMinutes.compareTo(
        b.startMinutes,
      ),
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    final currentMinutes =
        TimeOfDay.now().hour * 60 +
        TimeOfDay.now().minute;

    ScheduleData? nextSchedule;

    for (final schedule in _schedules) {
      if (schedule.startMinutes >
          currentMinutes) {
        nextSchedule = schedule;
        break;
      }
    }

    return AppCard(
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          Row(
            mainAxisAlignment:
                MainAxisAlignment
                    .spaceBetween,

            children: [
              Text(
                '次の予定',

                style: Theme.of(context)
                    .textTheme
                    .bodyMedium,
              ),

              IconButton(
                onPressed:
                    _addSchedule,

                icon: const Icon(
                  Icons.add,
                ),
              ),
            ],
          ),

          const SizedBox(
            height: 16,
          ),

          if (nextSchedule != null)
            NextScheduleView(
              schedule:
                  nextSchedule,

              currentMinutes:
                  currentMinutes,
            )
          else
            Text(
              '今日の予定は終了しました',

              style: Theme.of(context)
                  .textTheme
                  .titleMedium,
            ),

          const SizedBox(
            height: 24,
          ),

          const Divider(),

          const SizedBox(
            height: 16,
          ),

          InkWell(
            onTap:
                widget.onScheduleTap,

            borderRadius:
                BorderRadius.circular(
              12,
            ),

            child: Padding(
              padding:
                  const EdgeInsets.symmetric(
                vertical: 8,
              ),

              child: Row(
                mainAxisAlignment:
                    MainAxisAlignment
                        .spaceBetween,

                children: [
                  Text(
                    '今日の予定',

                    style: Theme.of(context)
                        .textTheme
                        .titleMedium,
                  ),

                  Row(
                    children: [
                      Text(
                        '${_schedules.length}件',
                      ),

                      const Icon(
                        Icons.chevron_right,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
