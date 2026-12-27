import 'package:flutter/material.dart';

import '../../../shared/widgets/app_card.dart';

class QuoteCard extends StatelessWidget {
  const QuoteCard({super.key});

  static const _quotes = [
    '小さな一歩でも、昨日より前へ。',
    '今日も自分のペースで大丈夫。',
    '休むことも、前に進む力だよ。',
    'できたことを、ひとつ数えてみよう。',
    '焦らなくていい。積み重ねが味方だよ。',
    '今日の自分に、やさしくね。',
    '一歩ずつで、ちゃんと届くよ。',
  ];

  @override
  Widget build(BuildContext context) {
    final theme =
        Theme.of(context);

    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 14,
      ),

      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.center,

        children: [
          // ==========================================
          // アイコン
          // ==========================================

          Container(
            width: 36,
            height: 36,

            decoration: BoxDecoration(
              color: theme.colorScheme.primary
                  .withValues(alpha: 0.12),

              shape: BoxShape.circle,
            ),

            child: Icon(
              Icons.auto_awesome_outlined,

              size: 20,

              color:
                  theme.colorScheme.primary,
            ),
          ),

          const SizedBox(width: 12),

          // ==========================================
          // ひとこと
          // ==========================================

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,

              mainAxisSize:
                  MainAxisSize.min,

              children: [
                Text(
                  '今日のひとこと',

                  style: theme
                      .textTheme
                      .bodyMedium,
                ),

                const SizedBox(height: 2),

                Text(
                  _quotes[DateTime.now().day % _quotes.length],

                  maxLines: 1,

                  overflow:
                      TextOverflow.ellipsis,

                  style: theme
                      .textTheme
                      .titleMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
