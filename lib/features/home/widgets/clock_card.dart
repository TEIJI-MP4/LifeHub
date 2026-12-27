import 'dart:async';
import 'package:flutter/material.dart';
import '../../../shared/widgets/app_card.dart';
class ClockCard extends StatefulWidget { const ClockCard({super.key}); @override State<ClockCard> createState() => _ClockCardState(); }
class _ClockCardState extends State<ClockCard> {
  Timer? _timer;
  @override void initState() { super.initState(); _timer = Timer.periodic(const Duration(seconds: 1), (_) { if (mounted) setState(() {}); }); }
  @override void dispose() { _timer?.cancel(); super.dispose(); }
  @override Widget build(BuildContext context) {
    final now = DateTime.now();
    final time = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    return AppCard(child: Row(children: [
      const Icon(Icons.schedule, size: 32),
      const SizedBox(width: 16),
      Column(crossAxisAlignment: CrossAxisAlignment.center, mainAxisAlignment: MainAxisAlignment.center, children: [
        Text('時計', style: Theme.of(context).textTheme.bodyMedium),
        Text(time, style: Theme.of(context).textTheme.headlineMedium),
      ]),
    ]));
  }
}
