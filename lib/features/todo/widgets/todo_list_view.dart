import 'package:flutter/material.dart';

import '../../../shared/widgets/app_card.dart';
import '../models/todo_data.dart';

class TodoListView extends StatelessWidget {
  final List<TodoData> todos;

  final Future<void> Function(
    TodoData,
  ) onChanged;

  final Future<void> Function(
    TodoData,
  ) onTap;

  const TodoListView({
    super.key,
    required this.todos,
    required this.onChanged,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        for (final todo in todos) ...[
          AppCard(
            padding: EdgeInsets.zero,

            child: ListTile(
              leading: Checkbox(
                value: todo.isCompleted,

                onChanged: (value) async {
                  todo.isCompleted =
                      value ?? false;

                  await onChanged(todo);
                },
              ),

              title: Text(
                todo.title,

                style: TextStyle(
                  decoration: todo.isCompleted
                      ? TextDecoration.lineThrough
                      : null,
                ),
              ),

              subtitle: todo.deadline == null
                  ? null
                  : Row(
                      children: [
                        Icon(
                          Icons.event_outlined,
                          size: 14,
                          color: theme
                              .colorScheme
                              .onSurfaceVariant,
                        ),

                        const SizedBox(
                          width: 4,
                        ),

                        Text(
                          '期限：'
                          '${todo.deadline!.month}/'
                          '${todo.deadline!.day} '
                          '${todo.deadline!.hour.toString().padLeft(2, '0')}:'
                          '${todo.deadline!.minute.toString().padLeft(2, '0')}',
                        ),
                      ],
                    ),

              onTap: () => onTap(todo),
            ),
          ),

          const SizedBox(height: 12),
        ],
      ],
    );
  }
}
