import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../shared/widgets/app_card.dart';
import 'models/event_data.dart';
import 'services/event_storage.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() =>
      _CalendarPageState();
}

class _CalendarPageState
    extends State<CalendarPage> {
  final _storage = EventStorage();

  DateTime _selectedDate = DateTime.now();
  List<EventData> _events = [];
  List<String> _genres = ['プライベート', 'ファミリー', '学校', '趣味', 'バイト'];

  @override
  void initState() {
    super.initState();
    _loadEvents();
    _loadGenres();
  }

  Future<void> _loadGenres() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList('calendar_genres');
    if (saved != null && saved.isNotEmpty && mounted) setState(() => _genres = saved);
  }

  Future<void> _saveGenres() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('calendar_genres', _genres);
  }

  Future<void> _loadEvents() async {
    final events = await _storage.load();

    if (!mounted) return;

    setState(() {
      _events = events;
    });
  }

  List<EventData> get _todayEvents {
    final events = _events
        .where(
          (event) =>
              event.occursOn(_selectedDate),
        )
        .toList();

    events.sort((a, b) {
      if (a.startTime == null) return 1;
      if (b.startTime == null) return -1;

      return a.startTime!.compareTo(
        b.startTime!,
      );
    });

    return events;
  }

  Future<void> _addEvent() async {
    final event =
        await _showEventDialog();

    if (event == null) return;

    setState(() {
      _events.add(event);
    });

    await _storage.save(_events);
  }

  Future<void> _editEvent(
    EventData event,
  ) async {
    final edited =
        await _showEventDialog(
      event: event,
    );

    if (edited == null) return;

    final index =
        _events.indexOf(event);

    if (index == -1) return;

    setState(() {
      _events[index] = edited;
    });

    await _storage.save(_events);
  }

  Future<void> _deleteEvent(
    EventData event,
  ) async {
    final result =
        await showDialog<bool>(
      context: context,

      builder: (context) {
        return AlertDialog(
          title: const Text(
            '予定を削除しますか？',
          ),

          content: Text(
            '「${event.title}」を削除します。',
          ),

          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(
                context,
                false,
              ),

              child: const Text(
                'キャンセル',
              ),
            ),

            FilledButton(
              onPressed: () =>
                  Navigator.pop(
                context,
                true,
              ),

              child: const Text(
                '削除',
              ),
            ),
          ],
        );
      },
    );

    if (result != true) return;

    setState(() {
      _events.remove(event);
    });

    await _storage.save(_events);
  }

  Future<EventData?> _showEventDialog({
    EventData? event,
  }) async {
    final titleController =
        TextEditingController(
      text: event?.title ?? '',
    );

    String? selectedTime =
        event?.startTime;

    RepeatType repeatType =
        event?.repeatType ??
            RepeatType.none;
    String category = event?.category ?? _genres.first;
    if (!_genres.contains(category)) category = _genres.first;

    final result =
        await showDialog<EventData>(
      context: context,

      builder: (context) {
        return StatefulBuilder(
          builder: (
            context,
            setDialogState,
          ) {
            return AlertDialog(
              title: Text(
                event == null
                    ? '予定を追加'
                    : '予定を編集',
              ),

              content:
                  SingleChildScrollView(
                child: Column(
                  mainAxisSize:
                      MainAxisSize.min,

                  children: [
                    TextField(
                      controller:
                          titleController,

                      autofocus: true,

                      decoration:
                          const InputDecoration(
                        labelText: '予定',

                        hintText:
                            '例：獣医生理学',
                      ),
                    ),

                    const SizedBox(
                      height: 16,
                    ),

                    ListTile(
                      contentPadding:
                          EdgeInsets.zero,

                      leading: const Icon(
                        Icons.access_time,
                      ),

                      title: const Text(
                        '時刻',
                      ),

                      subtitle: Text(
                        selectedTime ??
                            '時刻なし',
                      ),

                      onTap: () async {
                        final time =
                            await showTimePicker(
                          context: context,

                          initialTime:
                              TimeOfDay.now(),
                        );

                        if (time == null) {
                          return;
                        }

                        setDialogState(() {
                          selectedTime =
                              time.format(
                            context,
                          );
                        });
                      },
                    ),

                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('ジャンル'),
                      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                        Container(width: 14, height: 14, decoration: BoxDecoration(shape: BoxShape.circle, color: const [Color(0xFF34C759), Color(0xFF00C7BE), Color(0xFF007AFF), Color(0xFFFF9500), Color(0xFFFF2D55), Color(0xFFAF52DE), Color(0xFFFFCC00), Color(0xFF8E8E93)][_genres.indexOf(category).clamp(0, 7)])),
                        const SizedBox(width: 8),
                        Text(category),
                        const Icon(Icons.unfold_more, size: 18),
                      ]),
                      onTap: () async {
                        final picked = await showModalBottomSheet<String>(
                          context: context,
                          showDragHandle: true,
                          builder: (c) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
                            const Padding(padding: EdgeInsets.all(16), child: Align(alignment: Alignment.centerLeft, child: Text('ジャンル', style: TextStyle(fontWeight: FontWeight.w700)))),
                            for (int i = 0; i < _genres.length; i++)
                              ListTile(
                                leading: SizedBox(width: 56, child: Row(children: [
                                  Icon(_genres[i] == category ? Icons.check : null, size: 20),
                                  const SizedBox(width: 12),
                                  Container(width: 16, height: 16, decoration: BoxDecoration(shape: BoxShape.circle, color: const [Color(0xFF34C759), Color(0xFF00C7BE), Color(0xFF007AFF), Color(0xFFFF9500), Color(0xFFFF2D55), Color(0xFFAF52DE), Color(0xFFFFCC00), Color(0xFF8E8E93)][i % 8])),
                                ])),
                                title: Text(_genres[i]),
                                onTap: () => Navigator.pop(c, _genres[i]),
                              ),
                            const SizedBox(height: 12),
                          ])),
                        );
                        if (picked != null) setDialogState(() => category = picked);
                      },
                    ),
                    Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                      TextButton.icon(
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('ジャンルを削除'),
                        onPressed: _genres.length <= 1 ? null : () async {
                          final target = category;
                          final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(title: Text('「$target」を削除する？'), content: const Text('このジャンルの予定は、残っている最初のジャンルへ移るよ。'), actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('やめる')), FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('削除'))]));
                          if (ok == true) {
                            final remaining = _genres.where((g) => g != target).toList();
                            final fallback = remaining.first;
                            setState(() {
                              _genres = remaining;
                              _events = [for (final e in _events) e.category == target ? EventData(id: e.id, title: e.title, date: e.date, startTime: e.startTime, repeatType: e.repeatType, category: fallback) : e];
                            });
                            await _saveGenres();
                            await _storage.save(_events);
                            setDialogState(() => category = fallback);
                          }
                        },
                      ),
                      TextButton.icon(
                        icon: const Icon(Icons.add),
                        label: const Text('ジャンルを追加'),
                        onPressed: () async {
                          final controller = TextEditingController();
                          final name = await showDialog<String>(context: context, builder: (c) => AlertDialog(title: const Text('ジャンルを追加'), content: TextField(controller: controller, autofocus: true, decoration: const InputDecoration(hintText: '例：サークル')), actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('キャンセル')), FilledButton(onPressed: () => Navigator.pop(c, controller.text.trim()), child: const Text('追加'))]));
                          if (name != null && name.isNotEmpty && !_genres.contains(name)) {
                            setState(() => _genres = [..._genres, name]);
                            await _saveGenres();
                            setDialogState(() => category = name);
                          }
                        },
                      ),
                    ]),
                    DropdownButtonFormField<
                        RepeatType>(
                      initialValue:
                          repeatType,

                      decoration:
                          const InputDecoration(
                        labelText:
                            '繰り返し',
                      ),

                      items: const [
                        DropdownMenuItem(
                          value:
                              RepeatType.none,

                          child: Text(
                            '繰り返さない',
                          ),
                        ),

                        DropdownMenuItem(
                          value:
                              RepeatType.daily,

                          child: Text(
                            '毎日',
                          ),
                        ),

                        DropdownMenuItem(
                          value:
                              RepeatType.weekly,

                          child: Text(
                            '毎週',
                          ),
                        ),

                        DropdownMenuItem(
                          value:
                              RepeatType.monthly,

                          child: Text(
                            '毎月',
                          ),
                        ),
                      ],

                      onChanged: (value) {
                        if (value == null) {
                          return;
                        }

                        setDialogState(() {
                          repeatType =
                              value;
                        });
                      },
                    ),
                  ],
                ),
              ),

              actions: [
                TextButton(
                  onPressed: () =>
                      Navigator.pop(
                    context,
                  ),

                  child: const Text(
                    'キャンセル',
                  ),
                ),

                FilledButton(
                  onPressed: () {
                    final title =
                        titleController
                            .text
                            .trim();

                    if (title.isEmpty) {
                      return;
                    }

                    Navigator.pop(
                      context,

                      EventData(
                        id: event?.id ??
                            DateTime.now()
                                .millisecondsSinceEpoch
                                .toString(),

                        title: title,

                        date: event?.date ??
                            _selectedDate,

                        startTime:
                            selectedTime,

                        repeatType:
                            repeatType,
                        category: category,
                      ),
                    );
                  },

                  child: Text(
                    event == null
                        ? '追加'
                        : '保存',
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    titleController.dispose();

    return result;
  }

  String _repeatText(
    RepeatType type,
  ) {
    return switch (type) {
      RepeatType.none => '',
      RepeatType.daily => '毎日',
      RepeatType.weekly => '毎週',
      RepeatType.monthly => '毎月',
    };
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    final theme =
        Theme.of(context);

    final events =
        _todayEvents;

    return Scaffold(
      backgroundColor:
          Colors.transparent,

      appBar: AppBar(
        backgroundColor:
            Colors.transparent,

        surfaceTintColor:
            Colors.transparent,

        elevation: 0,

        title: const Text(
          'Calendar',
        ),
      ),

      body: ListView(
        padding:
            const EdgeInsets.fromLTRB(16, 16, 16, 120),

        children: [
          AppCard(
            padding: EdgeInsets.zero,

            child: CalendarDatePicker(
              initialDate:
                  _selectedDate,

              firstDate:
                  DateTime(2020),

              lastDate:
                  DateTime(2035),

              onDateChanged: (date) {
                setState(() {
                  _selectedDate =
                      date;
                });
              },
            ),
          ),

          const SizedBox(
            height: 24,
          ),

          AppCard(
            child: Row(
              children: [
                const Icon(Icons.event),
                const SizedBox(width: 12),
                Text(
                  '${_selectedDate.year}年'
                  '${_selectedDate.month}月'
                  '${_selectedDate.day}日',
                  style: theme.textTheme.titleLarge,
                ),
              ],
            ),
          ),

          const SizedBox(
            height: 16,
          ),

          if (events.isEmpty)
            const AppCard(
              child: Padding(
                padding:
                    EdgeInsets.all(24),

                child: Center(
                  child: Text(
                    'この日の予定はありません',
                  ),
                ),
              ),
            ),

          ...events.map(
            (event) {
              final repeat =
                  _repeatText(
                event.repeatType,
              );

              return Padding(
                padding:
                    const EdgeInsets.only(
                  bottom: 12,
                ),

                child: AppCard(
                  padding:
                      EdgeInsets.zero,

                  child: ListTile(
                    leading: SizedBox(
                      width: 55,

                      child: Text(
                        event.startTime ??
                            '—',
                      ),
                    ),

                    title: Text(
                      event.title,
                    ),

                    subtitle: Text(repeat.isEmpty ? event.category : '${event.category}・$repeat'),

                    onTap: () =>
                        _editEvent(
                      event,
                    ),

                    trailing:
                        IconButton(
                      icon: const Icon(
                        Icons
                            .delete_outline,
                      ),

                      onPressed: () =>
                          _deleteEvent(
                        event,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),

          const SizedBox(
            height: 4,
          ),

          FilledButton.icon(
            onPressed: _addEvent,

            icon: const Icon(
              Icons.add,
            ),

            label: const Text(
              'この日に予定を追加',
            ),

            style:
                FilledButton.styleFrom(
              backgroundColor:
                  Colors.grey.shade700,

              foregroundColor:
                  Colors.white,

              minimumSize:
                  const Size.fromHeight(
                52,
              ),

              shape:
                  RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(
                  16,
                ),
              ),
            ),
          ),

          const SizedBox(
            height: 80,
          ),
        ],
      ),
    );
  }
}
