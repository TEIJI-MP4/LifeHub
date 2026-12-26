import 'package:flutter/material.dart';

import '../models/schedule_data.dart';

class ScheduleListView extends StatelessWidget {
  final List<ScheduleData> schedules;
  final Function(ScheduleData) onTap;

  const ScheduleListView({
    super.key,
    required this.schedules,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: schedules
          .map(
            (schedule) => ScheduleListItem(
              schedule: schedule,
              onTap: onTap,
            ),
          )
          .toList(),
    );
  }
}

class ScheduleListItem extends StatelessWidget {
  final ScheduleData schedule;
  final Function(ScheduleData) onTap;

  const ScheduleListItem({
    super.key,
    required this.schedule,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onTap(schedule),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 10,
        ),
        child: Row(
          children: [
            SizedBox(
              width: 56,
              child: Text(
                schedule.startTime,
                style: Theme.of(context)
                    .textTheme
                    .bodyLarge,
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    schedule.title,
                    style: Theme.of(context)
                        .textTheme
                        .bodyLarge,
                  ),
                  Text(
                    '${schedule.startTime} - '
                    '${schedule.endTime}',
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall,
                  ),
                ],
              ),
            ),

            if (schedule.type ==
                ScheduleType.partTime)
              const Icon(
                Icons.directions_car_outlined,
                size: 18,
              ),
          ],
        ),
      ),
    );
  }
}
