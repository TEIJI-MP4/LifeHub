import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/auth/sync_service.dart';
import '../models/todo_data.dart';

class TodoStorage {
  static const _storageKey = 'todos';

  Future<List<TodoData>> load() async {
    final prefs =
        await SharedPreferences.getInstance();

    final savedTodos =
        prefs.getStringList(_storageKey);

    if (savedTodos == null) {
      return [];
    }

    final todos = <TodoData>[];
    for (final item in savedTodos) {
      try {
        todos.add(TodoData.fromJson(jsonDecode(item)));
      } catch (_) {}
    }

    // 以前のサンプルToDoだけが残っている場合は空にする
    const sampleTitles = {
      'レポートを書く',
      '買い物に行く',
      'メールを確認する',
    };
    if (todos.length == sampleTitles.length &&
        todos.every((todo) => sampleTitles.contains(todo.title))) {
      await save([]);
      return [];
    }

    return todos;
  }

  Future<void> save(
    List<TodoData> todos,
  ) async {
    final prefs =
        await SharedPreferences.getInstance();

    final data = todos.map((todo) {
      return jsonEncode(todo.toJson());
    }).toList();

    await prefs.setStringList(
      _storageKey,
      data,
    );

    SyncService.instance.pushSoon();
  }
}
