class YadoTask {
  final int? id;
  final String title;
  final String? note;
  final DateTime dueAt;
  final bool completed;
  final String status;

  const YadoTask({
    this.id,
    required this.title,
    this.note,
    required this.dueAt,
    this.completed = false,
    this.status = 'scheduled',
  });

  Map<String, Object?> toMap() => {
    'id': id,
    'title': title,
    'note': note,
    'due_at': dueAt.toIso8601String(),
    'completed': completed ? 1 : 0,
    'status': status,
  };

  factory YadoTask.fromMap(Map<String, Object?> map) => YadoTask(
    id: map['id'] as int,
    title: map['title'] as String,
    note: map['note'] as String?,
    dueAt: DateTime.parse(map['due_at'] as String),
    completed: (map['completed'] as int) == 1,
    status: map['status'] as String,
  );

  YadoTask copyWith({int? id, String? title, String? note, DateTime? dueAt, bool? completed, String? status}) =>
      YadoTask(
        id: id ?? this.id,
        title: title ?? this.title,
        note: note ?? this.note,
        dueAt: dueAt ?? this.dueAt,
        completed: completed ?? this.completed,
        status: status ?? this.status,
      );
}
