import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:my_drivly/core/common/widgets/base_widget.dart';
import 'package:my_drivly/core/config/color/app_colors.dart';
import 'package:my_drivly/core/config/routes/route_path.dart';
import 'package:my_drivly/core/config/theme/style.dart';
import 'package:my_drivly/core/services/reminder_service.dart';
import 'package:my_drivly/core/utils/show_snackbar.dart';
import 'package:my_drivly/features/routine/data/models/routine_item.dart';
import 'package:my_drivly/features/routine/data/repositories/routine_repository.dart';

class RoutineEditorPage extends StatefulWidget {
  final RoutineItem? routine;
  const RoutineEditorPage({super.key, this.routine});

  @override
  State<RoutineEditorPage> createState() => _RoutineEditorPageState();
}

class _RoutineEditorPageState extends State<RoutineEditorPage> {
  late final TextEditingController _titleCtrl;
  late TimeOfDay _time;
  late Set<int> _days; // empty = every day
  int _reminderMinutes = -1;
  bool _saving = false;

  RoutineItem? get _existing => widget.routine;

  static const _dayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  static const _reminders = [
    (-1, 'No reminder'),
    (0, 'At time'),
    (10, '10 min before'),
    (30, '30 min before'),
    (60, '1 hour before'),
  ];

  @override
  void initState() {
    super.initState();
    final r = _existing;
    _titleCtrl = TextEditingController(text: r?.title ?? '');
    final parts = (r?.time ?? '08:00').split(':');
    _time = TimeOfDay(
        hour: int.tryParse(parts[0]) ?? 8,
        minute: int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0);
    _days = {...?r?.days};
    _reminderMinutes = r?.reminderMinutes ?? -1;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time,
    );
    if (picked != null) setState(() => _time = picked);
  }

  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(RoutePath.routinesPath);
    }
  }

  Future<void> _save() async {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) {
      showSnackBar(message: 'Routine title is required');
      return;
    }
    setState(() => _saving = true);
    final r = _existing;
    final item = RoutineItem(
      id: r?.id ??
          '${DateTime.now().microsecondsSinceEpoch}-${DateTime.now().millisecond}',
      title: title,
      time:
          '${_time.hour.toString().padLeft(2, '0')}:${_time.minute.toString().padLeft(2, '0')}',
      days: _days.toList()..sort(),
      isActive: r?.isActive ?? true,
      reminderMinutes: _reminderMinutes,
      sortOrder: r?.sortOrder ?? 0,
      createdAt: r?.createdAt ?? DateTime.now().millisecondsSinceEpoch,
    );
    await RoutineRepository().save(item);
    await _schedule(item);
    if (mounted) _close();
  }

  Future<void> _schedule(RoutineItem item) async {
    if (item.reminderMinutes < 0) {
      await ReminderService.cancel('routine-${item.id}');
      return;
    }
    final parts = item.time.split(':');
    var hour = int.tryParse(parts[0]) ?? 8;
    var minute = int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0;
    if (item.reminderMinutes > 0) {
      final dt = DateTime(2000, 1, 1, hour, minute)
          .subtract(Duration(minutes: item.reminderMinutes));
      hour = dt.hour;
      minute = dt.minute;
    }
    await ReminderService.scheduleDaily(
      key: 'routine-${item.id}',
      title: 'Routine: ${item.title}',
      body: 'Time for ${item.title}',
      hour: hour,
      minute: minute,
    );
  }

  Future<void> _delete() async {
    final r = _existing;
    if (r == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete routine?'),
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
      await RoutineRepository().delete(r.id);
      await ReminderService.cancel('routine-${r.id}');
      if (mounted) _close();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BaseWidget(
      child: Scaffold(
        appBar: AppBar(
          title: Text(_existing == null ? 'New Routine' : 'Edit Routine'),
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
                hintText: 'e.g. Morning walk, Prayer, Gym',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide:
                        BorderSide(color: AppColors.primarySlate100)),
              ),
            ),
            Gap(20.h),

            // time
            InkWell(
              onTap: _pickTime,
              borderRadius: BorderRadius.circular(12.r),
              child: Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: AppColors.primarySlate100),
                ),
                child: Row(
                  children: [
                    Icon(Icons.schedule,
                        color: AppColors.primaryTextButtonColor),
                    Gap(12.w),
                    Text('Time',
                        style: interMedium.copyWith(
                            fontSize: 14.sp,
                            color: AppColors.primaryTextColor)),
                    const Spacer(),
                    Text(_time.format(context),
                        style: interSemiBold.copyWith(
                            fontSize: 16.sp,
                            color: AppColors.primaryTextButtonColor)),
                  ],
                ),
              ),
            ),
            Gap(20.h),

            // repeat days
            Text('Repeat on',
                style: interMedium.copyWith(
                    fontSize: 13.sp, color: AppColors.secondaryTextColor)),
            Gap(8.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(7, (i) {
                final day = i + 1;
                final sel = _days.contains(day);
                return InkWell(
                  onTap: () => setState(() {
                    if (sel) {
                      _days.remove(day);
                    } else {
                      _days.add(day);
                    }
                  }),
                  borderRadius: BorderRadius.circular(10.r),
                  child: Container(
                    width: 42.w,
                    height: 42.w,
                    decoration: BoxDecoration(
                      color: sel
                          ? AppColors.primaryTextButtonColor
                          : Colors.white,
                      borderRadius: BorderRadius.circular(10.r),
                      border: Border.all(
                        color: sel
                            ? AppColors.primaryTextButtonColor
                            : AppColors.primarySlate100,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        _dayLabels[i],
                        style: interSemiBold.copyWith(
                          fontSize: 13.sp,
                          color: sel ? Colors.white : AppColors.primarySlate600,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
            Gap(6.h),
            Text(
              _days.isEmpty ? 'No days selected = every day' : '',
              style: interRegular.copyWith(
                  fontSize: 11.sp, color: AppColors.secondaryTextColor),
            ),
            Gap(20.h),

            // reminder
            InkWell(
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
                if (picked != null) setState(() => _reminderMinutes = picked);
              },
              borderRadius: BorderRadius.circular(12.r),
              child: Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: AppColors.primarySlate100),
                ),
                child: Row(
                  children: [
                    Icon(Icons.notifications_outlined,
                        color: AppColors.primaryTextButtonColor),
                    Gap(12.w),
                    Text('Reminder',
                        style: interMedium.copyWith(
                            fontSize: 14.sp,
                            color: AppColors.primaryTextColor)),
                    const Spacer(),
                    Text(
                      _reminders
                          .firstWhere((r) => r.$1 == _reminderMinutes,
                              orElse: () => _reminders.first)
                          .$2,
                      style: interSemiBold.copyWith(
                          fontSize: 14.sp,
                          color: AppColors.primaryTextButtonColor),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
