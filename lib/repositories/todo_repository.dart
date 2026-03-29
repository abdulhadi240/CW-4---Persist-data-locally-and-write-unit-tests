import 'package:shared_preferences/shared_preferences.dart';
import '../models/todo_item.dart';

/// Abstract interface for the ToDo repository.
///
/// Using an abstract class allows us to swap the real implementation
/// with a mock during unit tests (required by the Mockito assignment).
abstract class TodoRepository {
  /// Load all stored [TodoItem]s.
  Future<List<TodoItem>> loadTodos();

  /// Persist the given list of [TodoItem]s.
  Future<void> saveTodos(List<TodoItem> todos);
}

/// Concrete implementation that stores todos in [SharedPreferences].
///
/// Data is serialised as a JSON string under the key [_kTodosKey].
class SharedPrefsTodoRepository implements TodoRepository {
  static const String _kTodosKey = 'todo_items';

  /// Optionally inject a [SharedPreferences] instance (useful for testing).
  final Future<SharedPreferences> Function() _prefsFactory;

  SharedPrefsTodoRepository({
    Future<SharedPreferences> Function()? prefsFactory,
  }) : _prefsFactory = prefsFactory ?? SharedPreferences.getInstance;

  @override
  Future<List<TodoItem>> loadTodos() async {
    final prefs = await _prefsFactory();
    final jsonString = prefs.getString(_kTodosKey);
    if (jsonString == null || jsonString.isEmpty) return [];
    try {
      return TodoItem.decodeList(jsonString);
    } catch (_) {
      // Corrupt data — start fresh.
      return [];
    }
  }

  @override
  Future<void> saveTodos(List<TodoItem> todos) async {
    final prefs = await _prefsFactory();
    await prefs.setString(_kTodosKey, TodoItem.encodeList(todos));
  }
}
