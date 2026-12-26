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
      final defaultTodos = [
        TodoData(title: 'レポートを書く'),
        TodoData(title: '買い物に行く'),
        TodoData(title: 'メールを確認する'),
      ];

      await save(defaultTodos);

      return defaultTodos;
    }

    return savedTodos.map((todo) {
      return TodoData.fromJson(
        jsonDecode(todo),
      );
    }).toList();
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
