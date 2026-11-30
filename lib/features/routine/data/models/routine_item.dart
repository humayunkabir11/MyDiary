class RoutineItem {
  final String id;
  final String title;
  final String time; // HH:mm
  final List<int> days; // DateTime.weekday values 1-7; empty = daily
  final bool isActive;
  final int reminderMinutes; // -1 = no reminder
  final int sortOrder;
  final int createdAt;

  RoutineItem({
    required this.id,
    required this.title,
    required this.time,
    this.days = const [],
    this.isActive = true,
    this.reminderMinutes = -1,
    this.sortOrder = 0,
    required this.createdAt,
  });

  factory RoutineItem.fromJson(Map<String, dynamic> j) => RoutineItem(
        id: j['id']?.toString() ?? '',
        title: j['title']?.toString() ?? '',
        time: j['time']?.toString() ?? '08:00',
        days: (j['days'] as List?)
                ?.map((e) => (e as num).toInt())
                .toList() ??
            const [],
        isActive: j['isActive'] != false,
        reminderMinutes:
            (j['reminderMinutes'] as num?)?.toInt() ?? -1,
        sortOrder: (j['sortOrder'] as num?)?.toInt() ?? 0,
        createdAt: (j['createdAt'] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'time': time,
        'days': days,
        'isActive': isActive,
        'reminderMinutes': reminderMinutes,
        'sortOrder': sortOrder,
        'createdAt': createdAt,
      };

  bool occursOn(DateTime date) =>
      days.isEmpty || days.contains(date.weekday);

  RoutineItem copyWith({
    String? title,
    String? time,
    List<int>? days,
    bool? isActive,
    int? reminderMinutes,
  }) =>
      RoutineItem(
        id: id,
        title: title ?? this.title,
        time: time ?? this.time,
        days: days ?? this.days,
        isActive: isActive ?? this.isActive,
        reminderMinutes: reminderMinutes ?? this.reminderMinutes,
        sortOrder: sortOrder,
        createdAt: createdAt,
      );
}
