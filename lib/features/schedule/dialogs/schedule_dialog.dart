import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/schedule_data.dart';

Future<ScheduleData?> showScheduleDialog({
  required BuildContext context,
  ScheduleData? schedule,
}) async {
  final title = TextEditingController(
    text: schedule?.title ?? '',
  );

  final travel = TextEditingController(
    text: '${schedule?.travelTimeMinutes ?? 30}',
  );

  TimeOfDay? start = schedule == null
      ? TimeOfDay(hour: (DateTime.now().hour + 1) % 24, minute: 0)
      : TimeOfDay(
          hour: schedule.startHour,
          minute: schedule.startMinute,
        );

  TimeOfDay? end = schedule == null
      ? TimeOfDay(hour: (DateTime.now().hour + 2) % 24, minute: 0)
      : TimeOfDay(
          hour: schedule.endHour,
          minute: schedule.endMinute,
        );

  ScheduleType type =
      schedule?.type ?? ScheduleType.normal;
  String repeat = schedule?.repeat ?? 'しない';
  String calendar = schedule?.calendar ?? '自宅';
  String? editing; // 'start' or 'end'

  final result =
      await showModalBottomSheet<ScheduleData>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      final dark =
          Theme.of(context).brightness ==
              Brightness.dark;

      return StatefulBuilder(
        builder: (context, setState) {
          final bg = dark
              ? const Color(0xFF1C1C1E)
              : const Color(0xFFF2F2F7);

          final card = dark
              ? const Color(0xFF2C2C2E)
              : Colors.white;

          Future<String?> pickOption(String title, List<String> options, String current) {
            return showModalBottomSheet<String>(
              context: context,
              showDragHandle: true,
              builder: (c) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
                Padding(padding: const EdgeInsets.all(16), child: Align(alignment: Alignment.centerLeft, child: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)))),
                for (final o in options)
                  ListTile(
                    leading: Icon(o == current ? Icons.check : null),
                    title: Text(o),
                    onTap: () => Navigator.pop(c, o),
                  ),
                const SizedBox(height: 12),
              ])),
            );
          }

          Widget timeRow(String label, TimeOfDay value, String key) {
            final active = editing == key;
            return InkWell(
              onTap: () => setState(() => editing = active ? null : key),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(children: [
                  Expanded(child: Text(label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600))),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: dark ? const Color(0xFF3A3A3C) : const Color(0xFFE5E5EA),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(value.format(context), style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: active ? Colors.red : null)),
                  ),
                ]),
              ),
            );
          }

          Widget timeWheel(bool isStart) {
            final value = isStart ? start! : end!;
            return SizedBox(
              height: 200,
              child: CupertinoDatePicker(
                mode: CupertinoDatePickerMode.time,
                use24hFormat: true,
                minuteInterval: 5,
                initialDateTime: DateTime(2026, 1, 1, value.hour, value.minute - value.minute % 5),
                onDateTimeChanged: (d) => setState(() {
                  final t = TimeOfDay(hour: d.hour, minute: d.minute);
                  if (isStart) { start = t; } else { end = t; }
                }),
              ),
            );
          }

          void save() {
            if (title.text.trim().isEmpty ||
                start == null ||
                end == null) {
              return;
            }
            final startMin = start!.hour * 60 + start!.minute;
            final endMin = end!.hour * 60 + end!.minute;
            if (endMin <= startMin) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('終了時刻は開始時刻より後にしてね')),
              );
              return;
            }

            Navigator.pop(
              context,
              ScheduleData(
                startHour: start!.hour,
                startMinute: start!.minute,
                endHour: end!.hour,
                endMinute: end!.minute,
                title: title.text.trim(),
                type: type,
                travelTimeMinutes:
                    type == ScheduleType.partTime
                        ? int.tryParse(
                              travel.text,
                            ) ??
                            30
                        : 0,
              ),
            );
          }

          return Container(
            height:
                MediaQuery.of(context)
                    .size
                    .height *
                .94,
            decoration: BoxDecoration(
              color: bg,
              borderRadius:
                  const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  // ヘッダー
                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment
                            .spaceBetween,
                    children: [
                      IconButton(
                        onPressed: () =>
                            Navigator.pop(
                              context,
                            ),
                        icon: const Icon(
                          Icons.close,
                          size: 32,
                        ),
                      ),
                      Text(
                        schedule == null
                            ? '新規予定'
                            : '予定を編集',
                        style:
                            const TextStyle(
                          fontSize: 22,
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        onPressed: save,
                        icon: Icon(
                          Icons.check_circle,
                          size: 34,
                          color: Theme.of(
                            context,
                          ).colorScheme.primary,
                        ),
                      ),
                    ],
                  ),

                  Expanded(
                    child:
                        SingleChildScrollView(
                      padding:
                          const EdgeInsets.all(
                        16,
                      ),
                      child: Column(
                        children: [
                          // 予定 / バイト
                          Container(
                            padding:
                                const EdgeInsets
                                    .all(4),
                            decoration:
                                BoxDecoration(
                              color: dark
                                  ? const Color(
                                      0xFF2C2C2E,
                                    )
                                  : const Color(
                                      0xFFE5E5EA,
                                    ),
                              borderRadius:
                                  BorderRadius
                                      .circular(
                                14,
                              ),
                            ),
                            child: Row(
                              children: [
                                for (final item
                                    in [
                                  [
                                    '予定',
                                    ScheduleType
                                        .normal,
                                  ],
                                  [
                                    'バイト',
                                    ScheduleType
                                        .partTime,
                                  ],
                                ])
                                  Expanded(
                                    child:
                                        GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          type = item[1]
                                              as ScheduleType;
                                        });
                                      },
                                      child:
                                          Container(
                                        padding:
                                            const EdgeInsets
                                                .symmetric(
                                          vertical:
                                              7,
                                        ),
                                        decoration:
                                            BoxDecoration(
                                          color: type ==
                                                  item[1]
                                              ? card
                                              : Colors
                                                  .transparent,
                                          borderRadius:
                                              BorderRadius
                                                  .circular(
                                            12,
                                          ),
                                        ),
                                        child:
                                            Center(
                                          child:
                                              Text(
                                            item[0]
                                                as String,
                                            style:
                                                const TextStyle(
                                              fontWeight:
                                                  FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),

                          const SizedBox(
                            height: 20,
                          ),

                          // タイトル
                          _card(
                            card,
                            Column(
                              children: [
                                TextField(
                                  controller:
                                      title,
                                  decoration:
                                      const InputDecoration(
                                    hintText:
                                        'タイトル',
                                    border:
                                        InputBorder
                                            .none,
                                  ),
                                ),
                                const Divider(),
                                const TextField(
                                  decoration:
                                      InputDecoration(
                                    hintText:
                                        '場所またはビデオ通話',
                                    border:
                                        InputBorder
                                            .none,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(
                            height: 20,
                          ),

                          // 時刻
                          _card(
                            card,
                            Column(
                              children: [
                                timeRow('開始', start!, 'start'),
                                if (editing == 'start') timeWheel(true),
                                const Divider(),
                                timeRow('終了', end!, 'end'),
                                if (editing == 'end') timeWheel(false),
                                if (type ==
                                    ScheduleType
                                        .partTime) ...[
                                  const Divider(),
                                  _row(
                                    '移動時間',
                                    '${travel.text}分',
                                    () => showDialog(
                                      context:
                                          context,
                                      builder:
                                          (_) =>
                                              AlertDialog(
                                        title:
                                            const Text(
                                          '移動時間',
                                        ),
                                        content:
                                            TextField(
                                          controller:
                                              travel,
                                          keyboardType:
                                              TextInputType
                                                  .number,
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed:
                                                () =>
                                                    Navigator.pop(
                                                      context,
                                                    ),
                                            child:
                                                const Text(
                                              '完了',
                                            ),
                                          ),
                                        ],
                                      ),
                                    ).then(
                                      (_) =>
                                          setState(
                                            () {},
                                          ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),

                          const SizedBox(
                            height: 20,
                          ),

                          _card(
                            card,
                            _row('繰り返し', repeat, () async {
                              final v = await pickOption('繰り返し', ['しない', '毎日', '毎週', '毎月', '毎年'], repeat);
                              if (v != null) setState(() => repeat = v);
                            }),
                          ),

                          const SizedBox(
                            height: 20,
                          ),

                          _card(
                            card,
                            _row('カレンダー', calendar, () async {
                              final prefs = await SharedPreferences.getInstance();
                              final genres = prefs.getStringList('calendar_genres') ?? ['プライベート', 'ファミリー', '学校', '趣味', 'バイト'];
                              final options = ['自宅', ...genres.where((g) => g != '自宅')];
                              if (!context.mounted) return;
                              final v = await pickOption('カレンダー', options, calendar);
                              if (v != null) setState(() => calendar = v);
                            }),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );

  title.dispose();
  travel.dispose();

  return result;
}

Widget _card(
  Color color,
  Widget child,
) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(
      horizontal: 20,
      vertical: 8,
    ),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(22),
    ),
    child: child,
  );
}

Widget _row(
  String title,
  String value,
  VoidCallback onTap,
) {
  return InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 18,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight:
                    FontWeight.w600,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 17,
              color: Colors.grey,
            ),
          ),
          const Icon(
            Icons.chevron_right,
            color: Colors.grey,
          ),
        ],
      ),
    ),
  );
}
