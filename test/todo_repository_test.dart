// ============================================================
//  Unit Tests – TodoProvider  &  TodoItem
//  Student : Abdul Hadi Arbi  |  ID: 20k1069
//
//  Tests use the Mockito package to mock TodoRepository so
//  that unit tests are fast and independent of SharedPreferences.
//
//  Run with:  flutter test
// ============================================================

import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:todo_app/models/todo_item.dart';
import 'package:todo_app/repositories/todo_provider.dart';
import 'package:todo_app/repositories/todo_repository.dart';

// Generates the mock class: MockTodoRepository
// After any change run: flutter pub run build_runner build
@GenerateMocks([TodoRepository])
import 'todo_repository_test.mocks.dart';

void main() {
  // ── Test Group 1 : TodoItem model ─────────────────────────────────────────
  group('TodoItem model', () {
    test('TEST 1 – toJson / fromJson round-trip preserves all fields', () {
      // Arrange
      const original = TodoItem(
        id: '123',
        title: 'Buy groceries',
        isCompleted: true,
      );

      // Act
      final json = original.toJson();
      final restored = TodoItem.fromJson(json);

      // Assert
      expect(restored.id, equals(original.id),
          reason: 'id should be preserved after serialisation round-trip');
      expect(restored.title, equals(original.title),
          reason: 'title should be preserved');
      expect(restored.isCompleted, equals(original.isCompleted),
          reason: 'isCompleted should be preserved');
    });

    test('TEST 2 – copyWith only changes the specified field', () {
      // Arrange
      const item = TodoItem(id: '1', title: 'Original', isCompleted: false);

      // Act
      final toggled = item.copyWith(isCompleted: true);

      // Assert
      expect(toggled.id, equals(item.id),
          reason: 'id must remain unchanged');
      expect(toggled.title, equals(item.title),
          reason: 'title must remain unchanged');
      expect(toggled.isCompleted, isTrue,
          reason: 'isCompleted should be updated to true');
    });

    test('TEST 3 – encodeList / decodeList round-trip', () {
      // Arrange
      final items = [
        const TodoItem(id: 'a', title: 'Task A', isCompleted: false),
        const TodoItem(id: 'b', title: 'Task B', isCompleted: true),
      ];

      // Act
      final encoded = TodoItem.encodeList(items);
      final decoded = TodoItem.decodeList(encoded);

      // Assert
      expect(decoded.length, equals(2));
      expect(decoded[0], equals(items[0]));
      expect(decoded[1], equals(items[1]));
    });
  });

  // ── Test Group 2 : TodoProvider (uses MockTodoRepository) ────────────────
  group('TodoProvider with MockTodoRepository', () {
    late MockTodoRepository mockRepo;
    late TodoProvider provider;

    setUp(() {
      mockRepo = MockTodoRepository();
      provider = TodoProvider(mockRepo);
    });

    // ── Test 4 ──────────────────────────────────────────────────────────────
    test(
        'TEST 4 – init() loads todos from repository and notifies listeners',
        () async {
      // Arrange: the mock returns a pre-populated list
      final stored = [
        const TodoItem(id: '1', title: 'Existing task', isCompleted: false),
      ];
      when(mockRepo.loadTodos()).thenAnswer((_) async => stored);

      // Act
      await provider.init();

      // Assert
      expect(provider.todos.length, equals(1),
          reason: 'Provider should contain 1 todo loaded from the repository');
      expect(provider.todos.first.title, equals('Existing task'));
      expect(provider.isLoading, isFalse,
          reason: 'isLoading should be false after init completes');
      verify(mockRepo.loadTodos()).called(1);
    });

    // ── Test 5 ──────────────────────────────────────────────────────────────
    test(
        'TEST 5 – addTodo() appends item and calls saveTodos once',
        () async {
      // Arrange
      when(mockRepo.loadTodos()).thenAnswer((_) async => []);
      when(mockRepo.saveTodos(any)).thenAnswer((_) async {});
      await provider.init();

      // Act
      await provider.addTodo('Write unit tests');

      // Assert
      expect(provider.todos.length, equals(1));
      expect(provider.todos.first.title, equals('Write unit tests'));
      expect(provider.todos.first.isCompleted, isFalse);
      verify(mockRepo.saveTodos(any)).called(1);
    });

    // ── Test 6 ──────────────────────────────────────────────────────────────
    test(
        'TEST 6 – toggleTodo() flips isCompleted and persists',
        () async {
      // Arrange
      when(mockRepo.loadTodos()).thenAnswer((_) async => [
            const TodoItem(id: '42', title: 'Study Flutter', isCompleted: false),
          ]);
      when(mockRepo.saveTodos(any)).thenAnswer((_) async {});
      await provider.init();

      // Act
      await provider.toggleTodo('42');

      // Assert – should now be completed
      expect(provider.todos.first.isCompleted, isTrue,
          reason: 'Toggle should mark the item as completed');
      verify(mockRepo.saveTodos(any)).called(1);

      // Act again – toggle back
      await provider.toggleTodo('42');
      expect(provider.todos.first.isCompleted, isFalse,
          reason: 'Second toggle should mark the item as NOT completed');
    });

    // ── Test 7 ──────────────────────────────────────────────────────────────
    test(
        'TEST 7 – deleteTodo() removes the correct item and persists',
        () async {
      // Arrange
      when(mockRepo.loadTodos()).thenAnswer((_) async => [
            const TodoItem(id: 'x', title: 'To keep', isCompleted: false),
            const TodoItem(id: 'y', title: 'To delete', isCompleted: false),
          ]);
      when(mockRepo.saveTodos(any)).thenAnswer((_) async {});
      await provider.init();

      // Act
      await provider.deleteTodo('y');

      // Assert
      expect(provider.todos.length, equals(1));
      expect(provider.todos.first.id, equals('x'),
          reason: 'Only the item with id "x" should remain');
      verify(mockRepo.saveTodos(any)).called(1);
    });

    // ── Test 8 ──────────────────────────────────────────────────────────────
    test(
        'TEST 8 – addTodo() ignores blank / whitespace-only strings',
        () async {
      // Arrange
      when(mockRepo.loadTodos()).thenAnswer((_) async => []);
      when(mockRepo.saveTodos(any)).thenAnswer((_) async {});
      await provider.init();

      // Act
      await provider.addTodo('   ');

      // Assert
      expect(provider.todos, isEmpty,
          reason: 'Blank input must not create a todo');
      verifyNever(mockRepo.saveTodos(any));
    });
  });
}
