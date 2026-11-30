class EventItem {
  final String id;
  final String title;
  final String dayKey; // yyyy-MM-dd
  final String? time; // HH:mm or null = all day
  final String type; // Birthday, Anniversary, Exam, Meeting, Appointment, Festival, Milestone, Other
  final bool repeatsYearly;
  final int reminderDaysBefore; // 0 = on the day, -1 = no reminder
  final int createdAt;

  EventItem({
    required this.id,
    required this.title,
    required this.dayKey,
    this.time,
    this.type = 'Other',
    this.repeatsYearly = false,
    this.reminderDaysBefore = 0,
    required this.createdAt,
  });

  static const types = [
    'Birthday',
    'Anniversary',
    'Exam',
    'Meeting',
    'Appointment',
    'Festival',
    'Milestone',
    'Other',
  ];

  factory EventItem.fromJson(Map<String, dynamic> j) => EventItem(
        id: j['id']?.toString() ?? '',
        title: j['title']?.toString() ?? '',
        dayKey: j['dayKey']?.toString() ?? '',
        time: j['time']?.toString(),
        type: j['type']?.toString() ?? 'Other',
        repeatsYearly: j['repeatsYearly'] == true,
        reminderDaysBefore:
            (j['reminderDaysBefore'] as num?)?.toInt() ?? 0,
        createdAt: (j['createdAt'] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'dayKey': dayKey,
        'time': time,
        'type': type,
        'repeatsYearly': repeatsYearly,
        'reminderDaysBefore': reminderDaysBefore,
        'createdAt': createdAt,
      };

  /// The next occurrence on/after [from]; yearly events roll forward a year.
  DateTime? nextOccurrence(DateTime from) {
    final d = DateTime.tryParse(dayKey);
    if (d == null) return null;
    var candidate = DateTime(d.year, d.month, d.day);
    if (!repeatsYearly) {
      return candidate.isBefore(DateTime(from.year, from.month, from.day))
          ? null
          : candidate;
    }
    while (candidate.isBefore(DateTime(from.year, from.month, from.day))) {
      candidate = DateTime(candidate.year + 1, candidate.month, candidate.day);
    }
    return candidate;
  }

  EventItem copyWith({
    String? title,
    String? dayKey,
    String? time,
    bool clearTime = false,
    String? type,
    bool? repeatsYearly,
    int? reminderDaysBefore,
  }) =>
      EventItem(
        id: id,
        title: title ?? this.title,
        dayKey: dayKey ?? this.dayKey,
        time: clearTime ? null : (time ?? this.time),
        type: type ?? this.type,
        repeatsYearly: repeatsYearly ?? this.repeatsYearly,
        reminderDaysBefore: reminderDaysBefore ?? this.reminderDaysBefore,
        createdAt: createdAt,
      );
}
