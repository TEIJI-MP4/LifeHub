import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../shared/widgets/app_card.dart';

class DateCard extends StatelessWidget {
  final VoidCallback onTap;

  const DateCard({
    super.key,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme =
        Theme.of(context);

    final now = DateTime.now();
    String date;
    try {
      date = DateFormat(
        'M/d (E)',
        'ja_JP',
      ).format(now);
    } catch (_) {
      // 日本語初期化が終わる前でも落とさない
      date = '${now.month}/${now.day}';
    }

    return AppCard(
      padding:
          EdgeInsets.zero,

      child: InkWell(
        borderRadius:
            BorderRadius.circular(
          20,
        ),

        onTap: onTap,

        child: Padding(
          padding:
              const EdgeInsets.all(
            16,
          ),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,

            mainAxisAlignment:
                MainAxisAlignment.center,

            children: [
              Text(
                '今日',

                style:
                    theme.textTheme.bodyMedium,
              ),

              const SizedBox(
                height: 8,
              ),

              Text(
                date,

                style:
                    theme.textTheme.titleLarge,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
