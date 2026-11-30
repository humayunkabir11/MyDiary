import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:my_drivly/core/common/widgets/base_widget.dart';
import 'package:my_drivly/core/config/color/app_colors.dart';
import 'package:my_drivly/core/config/routes/route_path.dart';
import 'package:my_drivly/core/config/theme/style.dart';
import 'package:my_drivly/core/services/reminder_service.dart';
import 'package:my_drivly/core/storage/local_db.dart';
import 'package:my_drivly/core/utils/app_date.dart';
import 'package:my_drivly/core/utils/show_snackbar.dart';
import 'package:my_drivly/features/tasks/data/models/task_item.dart';
import 'package:my_drivly/features/tasks/data/repositories/task_repository.dart';

class TaskEditorPage extends StatefulWidget {
  final TaskItem? task;
  const TaskEditorPage({super.key, this.task});

  @override
  State<TaskEditorPage> createState() => _TaskEditorPageState();
}

class _TaskEditorPageState extends State<TaskEditorPage> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _notesCtrl;
  late final TextEditingController _subtaskCtrl;

  int _priority = 1;
  DateTime? _dueDate;
  TimeOfDay? _dueTime;
  String _category = 'Personal';
  int _reminderMinutes = -1;
  late List<Map<String, dynamic>> _subtasks;
  bool _saving = false;

  static const _categories = [
    'Personal', 'Work', 'Study', 'Shopping', 'Health', 'Family', 'Other'
  ];
  static const _reminders = [
    (-1, 'No reminder'),
    (0, 'At due time'),
    (15, '15 min before'),
    (60, '1 hour before'),
    (1440, '1 day before'),
  ];

  TaskItem? get _existing => widget.task;

  @override
  void initState() {
    super.initState();
    final t = _existing;
    _titleCtrl = TextEditingController(text: t?.title ?? '');
    _notesCtrl = TextEditingController(text: t?.notes ?? '');
    _subtaskCtrl = TextEditingController();
    _priority = t?.priority ?? 1;
    _dueDate = t?.dueDayKey != null ? AppDate.parseDay(t!.dueDayKey) : null;
    _dueTime = _parseTime(t?.dueTime);
    _category = t?.category ?? 'Personal';
    _reminderMinutes = t?.reminderMinutes ?? -1;
    _subtasks = List.of(t?.subtasks ?? []);
  }

  TimeOfDay? _parseTime(String? hhmm) {
    if (hhmm == null || !hhmm.contains(':')) return null;
    final p = hhmm.split(':');
    return TimeOfDay(
        hour: int.tryParse(p[0]) ?? 0, minute: int.tryParse(p[1]) ?? 0);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _notesCtrl.dispose();
    _subtaskCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _dueTime ?? const TimeOfDay(hour: 9, minute: 0),
    );
    if (picked != null) setState(() => _dueTime = picked);
  }

  void _addSubtask() {
    final text = _subtaskCtrl.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _subtasks.add({
        'id': LocalDb.newId(),
        'title': text,
        'done': false,
      });
      _subtaskCtrl.clear();
    });
  }

  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(RoutePath.tasksPath);
    }
  }

  Future<void> _save() async {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) {
      showSnackBar(message: 'Task title is required');
      return;
    }
    setState(() => _saving = true);
    final t = _existing;
    final task = TaskItem(
      id: t?.id ?? LocalDb.newId(),
      title: title,
      notes: _notesCtrl.text.trim(),
      priority: _priority,
      dueDayKey: _dueDate != null ? AppDate.dayKey(_dueDate!) : null,
      dueTime: _dueTime != null
          ? '${_dueTime!.hour.toString().padLeft(2, '0')}:${_dueTime!.minute.toString().padLeft(2, '0')}'
          : null,
      isDone: t?.isDone ?? false,
      doneAt: t?.doneAt,
      subtasks: _subtasks,
      category: _category,
      reminderMinutes: _reminderMinutes,
      createdAt: t?.createdAt ?? DateTime.now().millisecondsSinceEpoch,
    );
    await TaskRepository().save(task);
    await _scheduleReminder(task);
    if (mounted) _close();
  }

  Future<void> _scheduleReminder(TaskItem task) async {
    if (task.reminderMinutes < 0 || task.dueDayKey == null) return;
    final date = AppDate.parseDay(task.dueDayKey);
    if (date == null) return;
    await ReminderService.scheduleForDateTime(
      key: 'task-${task.id}',
      title: 'Task: ${task.title}',
      body: 'Due ${task.dueTime ?? ''}'.trim(),
      date: date,
      time: task.dueTime,
      minutesBefore: task.reminderMinutes,
    );
  }

  Future<void> _delete() async {
    final t = _existing;
    if (t == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete task?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (ok == true) {
      await TaskRepository().delete(t.id);
      await ReminderService.cancel('task-${t.id}');
      if (mounted) _close();
    }
  }

  @override
  Widget build(BuildContext context) {
    final priorityColors = [
      AppColors.primarySlate400,
      AppColors.primaryTextButtonColor,
      AppColors.warning500,
      AppColors.primaryError400,
    ];
    return BaseWidget(
      child: Scaffold(
        appBar: AppBar(
          title: Text(_existing == null ? 'New Task' : 'Edit Task'),
          actions: [
            if (_existing != null)
              IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: _delete),
            TextButton(
              onPressed: _saving ? null : _save,
              child: Text('Save',
                  style: interSemiBold.copyWith(
                      color: AppColors.primaryTextButtonColor)),
            ),
          ],
        ),
        body: ListView(
          padding: EdgeInsets.all(16.w),
          children: [
            TextField(
              controller: _titleCtrl,
              style: interMedium.copyWith(
                  fontSize: 18.sp, color: AppColors.primaryTextColor),
              decoration: InputDecoration(
                hintText: 'Task title',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide:
                        BorderSide(color: AppColors.primarySlate100)),
              ),
            ),
            Gap(14.h),

            // priority
            Text('Priority',
                style: interMedium.copyWith(
                    fontSize: 13.sp, color: AppColors.secondaryTextColor)),
            Gap(8.h),
            Row(
              children: List.generate(4, (i) {
                final sel = _priority == i;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: i < 3 ? 8.w : 0),
                    child: InkWell(
                      onTap: () => setState(() => _priority = i),
                      borderRadius: BorderRadius.circular(10.r),
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 10.h),
                        decoration: BoxDecoration(
                          color: sel
                              ? priorityColors[i].withOpacity(0.15)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(10.r),
                          border: Border.all(
                            color: sel
                                ? priorityColors[i]
                                : AppColors.primarySlate100,
                            width: sel ? 1.5 : 1,
                          ),
                        ),
                        child: Text(
                          TaskItem.priorityNames[i],
                          textAlign: TextAlign.center,
                          style: interMedium.copyWith(
                            fontSize: 12.sp,
                            color: sel
                                ? priorityColors[i]
                                : AppColors.secondaryTextColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
            Gap(16.h),

            // due date/time
            Row(
              children: [
                Expanded(
                  child: _PickerTile(
                    icon: Icons.calendar_today_outlined,
                    label: _dueDate == null
                        ? 'No due date'
                        : DateFormat('EEE, d MMM yyyy').format(_dueDate!),
                    onTap: _pickDate,
                    onClear: _dueDate == null
                        ? null
                        : () => setState(() => _dueDate = null),
                  ),
                ),
                Gap(10.w),
                Expanded(
                  child: _PickerTile(
                    icon: Icons.schedule,
                    label: _dueTime == null
                        ? 'No time'
                        : _dueTime!.format(context),
                    onTap: _pickTime,
                    onClear:
                        _dueTime == null ? null : () => setState(() => _dueTime = null),
                  ),
                ),
              ],
            ),
            Gap(16.h),

            // category + reminder
            Row(
              children: [
                Expanded(
                  child: _PickerTile(
                    icon: Icons.category_outlined,
                    label: _category,
                    onTap: () async {
                      final picked = await showModalBottomSheet<String>(
                        context: context,
                        builder: (ctx) => SafeArea(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: _categories
                                .map((c) => ListTile(
                                      title: Text(c),
                                      onTap: () => Navigator.pop(ctx, c),
                                    ))
                                .toList(),
                          ),
                        ),
                      );
                      if (picked != null) setState(() => _category = picked);
                    },
                  ),
                ),
                Gap(10.w),
                Expanded(
                  child: _PickerTile(
                    icon: Icons.notifications_outlined,
                    label: _reminders
                        .firstWhere((r) => r.$1 == _reminderMinutes,
                            orElse: () => _reminders.first)
                        .$2,
                    onTap: () async {
                      final picked = await showModalBottomSheet<int>(
                        context: context,
                        builder: (ctx) => SafeArea(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: _reminders
                                .map((r) => ListTile(
                                      title: Text(r.$2),
                                      onTap: () => Navigator.pop(ctx, r.$1),
                                    ))
                                .toList(),
                          ),
                        ),
                      );
                      if (picked != null) {
                        setState(() => _reminderMinutes = picked);
                      }
                    },
                  ),
                ),
              ],
            ),
            Gap(20.h),

            // subtasks
            Text('Checklist',
                style: interMedium.copyWith(
                    fontSize: 13.sp, color: AppColors.secondaryTextColor)),
            Gap(8.h),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _subtaskCtrl,
                    decoration: InputDecoration(
                      hintText: 'Add a step...',
                      isDense: true,
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10.r),
                        borderSide:
                            BorderSide(color: AppColors.primarySlate100),
                      ),
                    ),
                    onSubmitted: (_) => _addSubtask(),
                  ),
                ),
                Gap(8.w),
                IconButton.filled(
                  onPressed: _addSubtask,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            ..._subtasks.asMap().entries.map((e) => Padding(
                  padding: EdgeInsets.only(bottom: 6.h),
                  child: Row(
                    children: [
                      Checkbox(
                        value: e.value['done'] == true,
                        onChanged: (v) => setState(() =>
                            e.value['done'] = v ?? false),
                        visualDensity: VisualDensity.compact,
                      ),
                      Expanded(
                        child: Text(
                          e.value['title']?.toString() ?? '',
                          style: interRegular.copyWith(
                            fontSize: 14.sp,
                            decoration: e.value['done'] == true
                                ? TextDecoration.lineThrough
                                : null,
                            color: e.value['done'] == true
                                ? AppColors.secondaryTextColor
                                : AppColors.primaryTextColor,
                          ),
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: Icon(Icons.close,
                            size: 18.sp, color: AppColors.primarySlate400),
                        onPressed: () =>
                            setState(() => _subtasks.removeAt(e.key)),
                      ),
                    ],
                  ),
                )),
            Gap(16.h),

            // notes
            TextField(
              controller: _notesCtrl,
              maxLines: 3,
              style: interRegular.copyWith(fontSize: 14.sp),
              decoration: InputDecoration(
                hintText: 'Notes (optional)',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide:
                      BorderSide(color: AppColors.primarySlate100),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PickerTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  const _PickerTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: AppColors.primarySlate100),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18.sp, color: AppColors.primarySlate500),
            Gap(8.w),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: interMedium.copyWith(
                  fontSize: 12.sp,
                  color: AppColors.primaryTextColor,
                ),
              ),
            ),
            if (onClear != null)
              GestureDetector(
                onTap: onClear,
                child: Icon(Icons.close,
                    size: 16.sp, color: AppColors.primarySlate400),
              )
            else
              Icon(Icons.arrow_drop_down,
                  size: 18.sp, color: AppColors.primarySlate400),
          ],
        ),
      ),
    );
  }
}
