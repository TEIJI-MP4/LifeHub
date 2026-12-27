import 'package:flutter/material.dart';

import '../../../shared/widgets/app_card.dart';
import '../../todo/models/todo_data.dart';
import '../../todo/services/todo_storage.dart';
import '../../todo/todo_page.dart';

class TodoCard extends StatefulWidget {
  const TodoCard({super.key});

  @override
  State<TodoCard> createState() =>
      _TodoCardState();
}

class _TodoCardState
    extends State<TodoCard> {
  final _storage = TodoStorage();

  List<TodoData> _todos = [];

  @override
  void initState() {
    super.initState();
    _loadTodos();
  }

  Future<void> _loadTodos() async {
    final todos = await _storage.load();

    if (!mounted) return;

    setState(() {
      _todos = todos;
    });
  }

  void _openTodoPage() {
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: true,

        pageBuilder: (
          context,
          animation,
          secondaryAnimation,
        ) {
          final dark = Theme.of(context).brightness == Brightness.dark;
          return DecoratedBox(
            decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: dark ? const [Color(0xFF111111), Color(0xFF252525)] : const [Color(0xFFE8ECF1), Color(0xFFF7F8FA)])),
            child: const TodoPage(),
          );
        },

        transitionsBuilder: (
          context,
          animation,
          secondaryAnimation,
          child,
        ) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },

        transitionDuration:
            const Duration(
          milliseconds: 200,
        ),
      ),
    ).then((_) {
      _loadTodos();
    });
  }

  @override
  Widget build(BuildContext context) {
    final completedCount = _todos
        .where(
          (todo) => todo.isCompleted,
        )
        .length;

    final totalCount =
        _todos.length;

    return AppCard(
      child: InkWell(
        onTap: _openTodoPage,

        borderRadius:
            BorderRadius.circular(16),

        child: Padding(
          padding:
              const EdgeInsets.all(4),

          child: Column(
            children: [
              Row(
                mainAxisAlignment:
                    MainAxisAlignment
                        .spaceBetween,

                children: [
                  Text(
                    '今日のToDo',

                    style: Theme.of(
                      context,
                    )
                        .textTheme
                        .bodyMedium,
                  ),

                  const Icon(
                    Icons.chevron_right,
                  ),
                ],
              ),

              const SizedBox(
                height: 16,
              ),

              Text(
                '$completedCount / '
                '$totalCount',

                style: Theme.of(
                  context,
                )
                    .textTheme
                    .headlineMedium,
              ),

              const SizedBox(
                height: 4,
              ),

              Text(
                'タスク達成',

                style: Theme.of(
                  context,
                )
                    .textTheme
                    .bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
