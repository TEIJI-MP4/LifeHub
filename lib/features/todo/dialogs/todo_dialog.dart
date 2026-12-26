import 'package:flutter/material.dart';

import '../models/todo_data.dart';

Future<TodoData?> showTodoDialog({
  required BuildContext context,
  TodoData? todo,
}) async {
  final controller = TextEditingController(
    text: todo?.title ?? '',
  );

  DateTime? selectedDeadline = todo?.deadline;

  final result = await showDialog<TodoData>(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (
          context,
          setState,
        ) {
          return AlertDialog(
            title: Text(
              todo == null
                  ? 'ToDoを追加'
                  : 'ToDoを編集',
            ),

            content: Column(
              mainAxisSize: MainAxisSize.min,

              children: [
                TextField(
                  controller: controller,

                  autofocus: true,

                  decoration: const InputDecoration(
                    hintText: 'やることを入力',
                  ),
                ),

                const SizedBox(height: 16),

                ListTile(
                  contentPadding: EdgeInsets.zero,

                  leading: const Icon(
                    Icons.event_outlined,
                  ),

                  title: const Text(
                    '期限',
                  ),

                  subtitle: selectedDeadline == null
                      ? const Text(
                          '期限なし',
                        )
                      : Text(
                          _formatDateTime(
                            selectedDeadline!,
                          ),
                        ),

                  trailing: selectedDeadline == null
                      ? null
                      : IconButton(
                          icon: const Icon(
                            Icons.close,
                          ),

                          onPressed: () {
                            setState(() {
                              selectedDeadline = null;
                            });
                          },
                        ),

                  onTap: () async {
                    final now = DateTime.now();

                    // =========================
                    // 日付選択
                    // =========================

                    final pickedDate =
                        await showDatePicker(
                      context: context,

                      initialDate:
                          selectedDeadline ?? now,

                      firstDate: DateTime(
                        now.year - 1,
                      ),

                      lastDate: DateTime(
                        now.year + 10,
                      ),
                    );

                    if (pickedDate == null) {
                      return;
                    }

                    if (!context.mounted) {
                      return;
                    }

                    // =========================
                    // 時間選択
                    // =========================

                    final pickedTime =
                        await showTimePicker(
                      context: context,

                      initialTime:
                          selectedDeadline == null
                              ? TimeOfDay.now()
                              : TimeOfDay.fromDateTime(
                                  selectedDeadline!,
                                ),
                    );

                    if (pickedTime == null) {
                      return;
                    }

                    // =========================
                    // 日付＋時間を合体
                    // =========================

                    setState(() {
                      selectedDeadline = DateTime(
                        pickedDate.year,
                        pickedDate.month,
                        pickedDate.day,
                        pickedTime.hour,
                        pickedTime.minute,
                      );
                    });
                  },
                ),
              ],
            ),

            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(
                    context,
                  );
                },

                child: const Text(
                  'キャンセル',
                ),
              ),

              FilledButton(
                onPressed: () {
                  final title =
                      controller.text.trim();

                  if (title.isEmpty) {
                    return;
                  }

                  Navigator.pop(
                    context,

                    TodoData(
                      title: title,

                      isCompleted:
                          todo?.isCompleted ?? false,

                      deadline:
                          selectedDeadline,
                    ),
                  );
                },

                child: Text(
                  todo == null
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

  controller.dispose();

  return result;
}

String _formatDateTime(
  DateTime date,
) {
  final hour =
      date.hour.toString().padLeft(
            2,
            '0',
          );

  final minute =
      date.minute.toString().padLeft(
            2,
            '0',
          );

  return '${date.month}/${date.day} '
      '$hour:$minute';
}
