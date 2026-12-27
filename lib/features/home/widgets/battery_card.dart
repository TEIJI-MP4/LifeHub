import 'package:flutter/material.dart';
import '../../../shared/widgets/app_card.dart';
class BatteryCard extends StatelessWidget {
  const BatteryCard({super.key});
  @override Widget build(BuildContext context) {
    return AppCard(child: Row(children: [
      const Icon(Icons.battery_std, size: 32),
      const SizedBox(width: 16),
      Column(crossAxisAlignment: CrossAxisAlignment.center, mainAxisAlignment: MainAxisAlignment.center, children: [
        Text('バッテリー', style: Theme.of(context).textTheme.bodyMedium),
        Text('iPhoneのブラウザでは取得できません', style: Theme.of(context).textTheme.titleMedium),
      ]),
    ]));
  }
}
