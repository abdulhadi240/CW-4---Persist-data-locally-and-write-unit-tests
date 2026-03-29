import 'package:flutter/foundation.dart';
import '../models/todo_item.dart';
import 'todo_repository.dart';

/// [ChangeNotifier] that manages the list of [TodoItem]s and
/// delegates persistence to a [TodoRepository].
class TodoProvider extends ChangeNotifier {
  final TodoRepository _repository;

  List<TodoItem> _todos = [];
  bool _isLoading = false;
  String? _error;

  TodoProvider(this._repository);

  // ── Getters ──────────────────────────────────────────────────────────────

  List<TodoItem> get todos => List.unmodifiable(_todos);
  bool get isLoading => _isLoading;
  String? get error => _error;

  int get totalCount => _todos.length;
  int get completedCount => _todos.where((t) => t.isCompleted).length;
  int get pendingCount => totalCount - completedCount;

  // ── Initialisation ───────────────────────────────────────────────────────

  /// Call once at startup to load persisted todos.
  Future<void> init() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _todos = await _repository.loadTodos();
    } catch (e) {
      _error = 'Failed to load todos: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ── CRUD operations ──────────────────────────────────────────────────────

  /// Add a new todo with the given [title].
  Future<void> addTodo(String title) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;

    final newItem = TodoItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: trimmed,
    );

    _todos = [..._todos, newItem];
    notifyListeners();
    await _persist();
  }

  /// Toggle the completed state of the todo identified by [id].
  Future<void> toggleTodo(String id) async {
    _todos = _todos.map((t) {
      if (t.id == id) return t.copyWith(isCompleted: !t.isCompleted);
      return t;
    }).toList();
    notifyListeners();
    await _persist();
  }

  /// Remove the todo identified by [id].
  Future<void> deleteTodo(String id) async {
    _todos = _todos.where((t) => t.id != id).toList();
    notifyListeners();
    await _persist();
  }

  /// Update the title of an existing todo identified by [id].
  Future<void> updateTodoTitle(String id, String newTitle) async {
    final trimmed = newTitle.trim();
    if (trimmed.isEmpty) return;

    _todos = _todos.map((t) {
      if (t.id == id) return t.copyWith(title: trimmed);
      return t;
    }).toList();
    notifyListeners();
    await _persist();
  }

  // ── Private helpers ──────────────────────────────────────────────────────

  Future<void> _persist() async {
    try {
      await _repository.saveTodos(_todos);
    } catch (e) {
      _error = 'Failed to save todos: $e';
      notifyListeners();
    }
  }
}
