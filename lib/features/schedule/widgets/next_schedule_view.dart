import 'package:flutter/material.dart';

import '../models/schedule_data.dart';

class NextScheduleView extends StatelessWidget {
  final ScheduleData schedule;
  final int currentMinutes;

  const NextScheduleView({
    super.key,
    required this.schedule,
    required this.currentMinutes,
  });

  @override
  Widget build(BuildContext context) {
    final minutesUntil =
        schedule.startMinutes - currentMinutes;

    final hours = minutesUntil ~/ 60;
    final minutes = minutesUntil % 60;

    final remainingText = hours > 0
        ? minutes > 0
            ? 'あと $hours時間 $minutes分'
            : 'あと $hours時間'
        : 'あと $minutes分';

    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              schedule.startTime,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    schedule.title,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium,
                  ),
                  Text(
                    '${schedule.startTime} - '
                    '${schedule.endTime}',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        Text(
          remainingText,
          style: Theme.of(context)
              .textTheme
              .bodyLarge,
        ),

        if (schedule.type ==
            ScheduleType.partTime) ...[
          const SizedBox(height: 8),
          Text(
            '🚗 ${schedule.travelTimeMinutes}分の移動',
            style: Theme.of(context)
                .textTheme
                .bodyMedium,
          ),
          Text(
            '${schedule.departureTime}に出発',
            style: Theme.of(context)
                .textTheme
                .bodyLarge,
          ),
        ],
      ],
    );
  }
}
