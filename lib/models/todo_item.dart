import 'dart:convert';

/// Represents a single ToDo item.
///
/// Each item has:
///  - [id]        : unique identifier (millisecondsSinceEpoch string)
///  - [title]     : the text of the task
///  - [isCompleted]: whether the task has been marked done
class TodoItem {
  final String id;
  final String title;
  final bool isCompleted;

  const TodoItem({
    required this.id,
    required this.title,
    this.isCompleted = false,
  });

  /// Creates a copy of this item with the given fields replaced.
  TodoItem copyWith({
    String? id,
    String? title,
    bool? isCompleted,
  }) {
    return TodoItem(
      id: id ?? this.id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  /// Serialize to a JSON map for storage.
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'isCompleted': isCompleted,
      };

  /// Deserialize from a JSON map.
  factory TodoItem.fromJson(Map<String, dynamic> json) => TodoItem(
        id: json['id'] as String,
        title: json['title'] as String,
        isCompleted: json['isCompleted'] as bool? ?? false,
      );

  /// Encode list of [TodoItem]s to a JSON string.
  static String encodeList(List<TodoItem> items) =>
      jsonEncode(items.map((e) => e.toJson()).toList());

  /// Decode a JSON string to a list of [TodoItem]s.
  static List<TodoItem> decodeList(String source) {
    final List<dynamic> list = jsonDecode(source) as List<dynamic>;
    return list
        .map((e) => TodoItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TodoItem &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          isCompleted == other.isCompleted;

  @override
  int get hashCode => id.hashCode ^ title.hashCode ^ isCompleted.hashCode;

  @override
  String toString() =>
      'TodoItem(id: $id, title: $title, isCompleted: $isCompleted)';
}
