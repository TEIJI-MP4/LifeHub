import 'package:flutter/material.dart';

import '../../../shared/widgets/app_card.dart';
import 'dialogs/todo_dialog.dart';
import 'models/todo_data.dart';
import 'services/todo_storage.dart';
import 'widgets/todo_list_view.dart';

class TodoPage extends StatefulWidget {
  const TodoPage({super.key});

  @override
  State<TodoPage> createState() =>
      _TodoPageState();
}

class _TodoPageState
    extends State<TodoPage> {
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

  Future<void> _addTodo() async {
    final todo = await showTodoDialog(
      context: context,
    );

    if (todo == null) return;

    setState(() {
      _todos.add(todo);
    });

    await _storage.save(_todos);
  }

  Future<void> _updateTodo(
    TodoData todo,
  ) async {
    setState(() {});
    await _storage.save(_todos);
  }

  Future<void> _editTodo(
    TodoData todo,
  ) async {
    final editedTodo = await showTodoDialog(
      context: context,
      todo: todo,
    );

    if (editedTodo == null) return;

    final index = _todos.indexOf(todo);

    if (index == -1) return;

    setState(() {
      _todos[index] = editedTodo;
    });

    await _storage.save(_todos);
  }

  Future<void> _deleteTodo(
    TodoData todo,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'ToDoを削除しますか？',
          ),
          content: Text(
            '「${todo.title}」を削除します。',
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(context, false),
              child: const Text('キャンセル'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.pop(context, true),
              child: const Text('削除'),
            ),
          ],
        );
      },
    );

    if (result != true) return;

    setState(() {
      _todos.remove(todo);
    });

    await _storage.save(_todos);
  }

  Future<void> _showTodoActions(
    TodoData todo,
  ) async {
    final action =
        await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return SafeArea(
          child: AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading:
                      const Icon(Icons.edit),
                  title:
                      const Text('ToDoを編集'),
                  onTap: () =>
                      Navigator.pop(
                    context,
                    'edit',
                  ),
                ),
                ListTile(
                  leading: const Icon(
                    Icons.delete_outline,
                  ),
                  title:
                      const Text('ToDoを削除'),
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
      await _editTodo(todo);
    }

    if (action == 'delete') {
      await _deleteTodo(todo);
    }
  }

  @override
  Widget build(BuildContext context) {
    final remainingCount = _todos
        .where(
          (todo) => !todo.isCompleted,
        )
        .length;

    return Material(
      type: MaterialType.transparency,

      child: Scaffold(
        backgroundColor: Colors.transparent,

        extendBodyBehindAppBar: true,

        appBar: AppBar(
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          title: const Text('ToDo'),
        ),

        floatingActionButton: Padding(
          // 下部ナビと重ならないよう上にずらす
          padding: const EdgeInsets.only(bottom: 120),
          child: FloatingActionButton(
            onPressed: _addTodo,
            child: const Icon(Icons.add),
          ),
        ),

        body: _todos.isEmpty
            ? const Center(
                child: AppCard(
                  child: Text(
                    'ToDoはありません',
                  ),
                ),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(
                  16,
                  100,
                  16,
                  80,
                ),
                children: [
                  AppCard(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          '残り $remainingCount件',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall,
                        ),

                        const SizedBox(
                          height: 16,
                        ),

                        TodoListView(
                          todos: _todos,
                          onChanged: _updateTodo,
                          onTap: _showTodoActions,
                          onDelete: _deleteTodo,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
