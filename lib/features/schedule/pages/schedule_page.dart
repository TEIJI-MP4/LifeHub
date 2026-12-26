import 'package:flutter/material.dart';

import '../../../shared/widgets/app_card.dart';
import '../dialogs/schedule_dialog.dart';
import '../models/schedule_data.dart';
import '../services/schedule_storage.dart';


class SchedulePage extends StatefulWidget {
  final VoidCallback onBack;

  const SchedulePage({
    super.key,
    required this.onBack,
  });

  @override
  State<SchedulePage> createState() =>
      _SchedulePageState();
}


class _SchedulePageState
    extends State<SchedulePage> {

  final _storage =
      ScheduleStorage();


  List<ScheduleData> _schedules =
      [];


  @override
  void initState() {
    super.initState();

    _loadSchedules();
  }


  Future<void> _loadSchedules() async {

    final schedules =
        await _storage.load();


    if (!mounted) return;


    setState(() {

      _schedules =
          schedules;

      _sortSchedules();
    });
  }


  Future<void> _addSchedule() async {

    final schedule =
        await showScheduleDialog(
      context: context,
    );


    if (schedule == null) {
      return;
    }


    setState(() {

      _schedules.add(
        schedule,
      );

      _sortSchedules();
    });


    await _storage.save(
      _schedules,
    );
  }


  Future<void> _editSchedule(
    ScheduleData schedule,
  ) async {

    final edited =
        await showScheduleDialog(
      context: context,
      schedule: schedule,
    );


    if (edited == null) {
      return;
    }


    final index =
        _schedules.indexOf(
      schedule,
    );


    if (index == -1) {
      return;
    }


    setState(() {

      _schedules[index] =
          edited;

      _sortSchedules();
    });


    await _storage.save(
      _schedules,
    );
  }


  Future<void> _deleteSchedule(
    ScheduleData schedule,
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
            '「${schedule.title}」を削除します。',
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


    if (result != true) {
      return;
    }


    setState(() {

      _schedules.remove(
        schedule,
      );
    });


    await _storage.save(
      _schedules,
    );
  }


  void _sortSchedules() {

    _schedules.sort(

      (a, b) =>
          a.startMinutes.compareTo(
        b.startMinutes,
      ),
    );
  }


  Future<void> _showActions(
    ScheduleData schedule,
  ) async {

    final action =
        await showModalBottomSheet<String>(

      context: context,


      backgroundColor:
          Colors.transparent,


      barrierColor:
          Colors.black26,


      builder: (context) {

        return SafeArea(

          child: AppCard(

            padding:
                EdgeInsets.zero,


            child: Column(

              mainAxisSize:
                  MainAxisSize.min,


              children: [

                ListTile(

                  leading:
                      const Icon(
                    Icons.edit,
                  ),


                  title:
                      const Text(
                    '予定を編集',
                  ),


                  onTap: () =>
                      Navigator.pop(
                    context,
                    'edit',
                  ),
                ),


                ListTile(

                  leading:
                      const Icon(
                    Icons.delete_outline,
                  ),


                  title:
                      const Text(
                    '予定を削除',
                  ),


                  onTap: () =>
                      Navigator.pop(
                    context,
                    'delete',
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );


    if (action == 'edit') {

      await _editSchedule(
        schedule,
      );
    }


    if (action == 'delete') {

      await _deleteSchedule(
        schedule,
      );
    }
  }


  @override
  Widget build(
    BuildContext context,
  ) {

    return Scaffold(

      backgroundColor:
          Colors.transparent,


      appBar: AppBar(

        backgroundColor:
            Colors.transparent,


        surfaceTintColor:
            Colors.transparent,


        shadowColor:
            Colors.transparent,


        elevation: 0,


        leading: IconButton(

          icon: const Icon(
            Icons.arrow_back,
          ),


          onPressed:
              widget.onBack,
        ),


        title: const Text(
          '今日の予定',
        ),


        actions: [

          IconButton(

            onPressed:
                _addSchedule,


            icon: const Icon(
              Icons.add,
            ),
          ),
        ],
      ),


      body: _schedules.isEmpty

          ? const Center(

              child: Text(
                '今日の予定はありません',
              ),
            )


          : ListView.builder(

              padding:
                  const EdgeInsets.fromLTRB(
                16,
                16,
                16,
                80,
              ),


              itemCount:
                  _schedules.length,


              itemBuilder:
                  (context, index) {

                final schedule =
                    _schedules[index];


                return Padding(

                  padding:
                      const EdgeInsets.only(
                    bottom: 12,
                  ),


                  child: AppCard(

                    padding:
                        EdgeInsets.zero,


                    child: ListTile(

                      onTap: () =>
                          _showActions(
                        schedule,
                      ),


                      leading: Column(

                        mainAxisAlignment:
                            MainAxisAlignment
                                .center,


                        children: [

                          Text(
                            schedule.startTime,

                            style:
                                const TextStyle(
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),


                          Text(
                            schedule.endTime,

                            style:
                                const TextStyle(
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),


                      title: Text(
                        schedule.title,
                      ),


                      subtitle:

                          schedule.type ==
                                  ScheduleType
                                      .partTime

                              ? Text(

                                  '🚗 '
                                  '${schedule.travelTimeMinutes}分の移動\n'
                                  '${schedule.departureTime}に出発',
                                )

                              : null,
                    ),
                  ),
                );
              },
            ),
    );
  }
}
