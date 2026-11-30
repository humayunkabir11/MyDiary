class TaskItem {
  final String id;
  final String title;
  final String notes;
  final int priority; // 0 low, 1 medium, 2 high, 3 urgent
  final String? dueDayKey; // yyyy-MM-dd, null = no date
  final String? dueTime; // HH:mm
  final bool isDone;
  final int? doneAt;
  final List<Map<String, dynamic>> subtasks; // [{id,title,done}]
  final String category;
  final int reminderMinutes; // -1 = no reminder
  final int createdAt;

  TaskItem({
    required this.id,
    required this.title,
    this.notes = '',
    this.priority = 1,
    this.dueDayKey,
    this.dueTime,
    this.isDone = false,
    this.doneAt,
    this.subtasks = const [],
    this.category = 'Personal',
    this.reminderMinutes = -1,
    required this.createdAt,
  });

  static const priorityNames = ['Low', 'Medium', 'High', 'Urgent'];

  factory TaskItem.fromJson(Map<String, dynamic> j) => TaskItem(
        id: j['id']?.toString() ?? '',
        title: j['title']?.toString() ?? '',
        notes: j['notes']?.toString() ?? '',
        priority: (j['priority'] as num?)?.toInt() ?? 1,
        dueDayKey: j['dueDayKey']?.toString(),
        dueTime: j['dueTime']?.toString(),
        isDone: j['isDone'] == true,
        doneAt: (j['doneAt'] as num?)?.toInt(),
        subtasks: (j['subtasks'] as List?)
                ?.whereType<Map>()
                .map((e) => Map<String, dynamic>.from(e))
                .toList() ??
            const [],
        category: j['category']?.toString() ?? 'Personal',
        reminderMinutes: (j['reminderMinutes'] as num?)?.toInt() ?? -1,
        createdAt: (j['createdAt'] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'notes': notes,
        'priority': priority,
        'dueDayKey': dueDayKey,
        'dueTime': dueTime,
        'isDone': isDone,
        'doneAt': doneAt,
        'subtasks': subtasks,
        'category': category,
        'reminderMinutes': reminderMinutes,
        'createdAt': createdAt,
      };

  TaskItem copyWith({
    String? title,
    String? notes,
    int? priority,
    String? dueDayKey,
    bool clearDueDay = false,
    String? dueTime,
    bool clearDueTime = false,
    bool? isDone,
    int? doneAt,
    List<Map<String, dynamic>>? subtasks,
    String? category,
    int? reminderMinutes,
  }) =>
      TaskItem(
        id: id,
        title: title ?? this.title,
        notes: notes ?? this.notes,
        priority: priority ?? this.priority,
        dueDayKey: clearDueDay ? null : (dueDayKey ?? this.dueDayKey),
        dueTime: clearDueTime ? null : (dueTime ?? this.dueTime),
        isDone: isDone ?? this.isDone,
        doneAt: doneAt ?? this.doneAt,
        subtasks: subtasks ?? this.subtasks,
        category: category ?? this.category,
        reminderMinutes: reminderMinutes ?? this.reminderMinutes,
        createdAt: createdAt,
      );

  int get completedSubtasks =>
      subtasks.where((s) => s['done'] == true).length;

  bool get hasSubtasks => subtasks.isNotEmpty;
}
