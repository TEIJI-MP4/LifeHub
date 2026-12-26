import 'package:flutter/material.dart';

import '../models/event_data.dart';

class EventList extends StatelessWidget {
  final List<EventData> events;

  final Future<void> Function(
    EventData,
  ) onTap;

  const EventList({
    super.key,
    required this.events,
    required this.onTap,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    if (events.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(
          child: Text(
            'この日の予定はありません',
          ),
        ),
      );
    }

    final sortedEvents =
        List<EventData>.from(events)
          ..sort((a, b) {
            if (a.startTime == null &&
                b.startTime == null) {
              return 0;
            }

            if (a.startTime == null) {
              return 1;
            }

            if (b.startTime == null) {
              return -1;
            }

            return a.startTime!.compareTo(
              b.startTime!,
            );
          });

    return Column(
      children: sortedEvents.map(
        (event) {
          return ListTile(
            contentPadding:
                EdgeInsets.zero,

            leading: SizedBox(
              width: 56,

              child: event.startTime == null
                  ? const Icon(
                      Icons.event_outlined,
                    )
                  : Text(
                      event.startTime!,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium,
                    ),
            ),

            title: Text(
              event.title,
            ),

            subtitle: _buildRepeatText(
              context,
              event,
            ),

            trailing: const Icon(
              Icons.chevron_right,
            ),

            onTap: () => onTap(event),
          );
        },
      ).toList(),
    );
  }

  Widget? _buildRepeatText(
    BuildContext context,
    EventData event,
  ) {
    final text = switch (event.repeatType) {
      RepeatType.none => null,
      RepeatType.daily => '毎日',
      RepeatType.weekly => '毎週',
      RepeatType.monthly => '毎月',
    };

    if (text == null) {
      return null;
    }

    return Text(
      text,
      style: Theme.of(context)
          .textTheme
          .bodySmall,
    );
  }
}
