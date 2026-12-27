import 'package:flutter/material.dart';

import '../../../shared/widgets/app_card.dart';

class ProgressCard extends StatelessWidget {
  final int completedCount;
  final int totalCount;

  const ProgressCard({
    super.key,
    required this.completedCount,
    required this.totalCount,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center, mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '今日の目標',
            style: Theme.of(context)
                .textTheme
                .bodyMedium,
          ),

          const SizedBox(height: 8),

          Text(
            '$completedCount / $totalCount',
            style: Theme.of(context)
                .textTheme
                .headlineMedium,
          ),

          const SizedBox(height: 4),

          Text(
            'タスク達成',
            style: Theme.of(context)
                .textTheme
                .bodyMedium,
          ),
        ],
      ),
    );
  }
}
