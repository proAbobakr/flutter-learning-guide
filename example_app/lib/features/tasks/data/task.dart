/// A Kotlin `data class` written by hand: fields, copyWith and JSON mapping.
class Task {
  const Task({
    required this.id,
    required this.title,
    this.notes = '',
    this.done = false,
  });

  factory Task.fromJson(Map<String, dynamic> json) => Task(
    id: json['id'] as int,
    title: json['title'] as String,
    notes: json['notes'] as String? ?? '',
    done: json['done'] as bool? ?? false,
  );

  final int id;
  final String title;
  final String notes;
  final bool done;

  Task copyWith({String? title, String? notes, bool? done}) => Task(
    id: id,
    title: title ?? this.title,
    notes: notes ?? this.notes,
    done: done ?? this.done,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'notes': notes,
    'done': done,
  };
}
