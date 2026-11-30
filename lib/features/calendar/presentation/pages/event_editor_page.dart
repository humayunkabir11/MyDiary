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
import 'package:my_drivly/features/calendar/data/models/event_item.dart';
import 'package:my_drivly/features/calendar/data/repositories/event_repository.dart';

class EventEditorPage extends StatefulWidget {
  final EventItem? event;
  final DateTime? initialDate;
  const EventEditorPage({super.key, this.event, this.initialDate});

  @override
  State<EventEditorPage> createState() => _EventEditorPageState();
}

class _EventEditorPageState extends State<EventEditorPage> {
  late final TextEditingController _titleCtrl;
  late DateTime _date;
  TimeOfDay? _time; // null = all day
  String _type = 'Other';
  bool _yearly = false;
  int _reminderDays = 0; // 0 = day of, -1 = none
  bool _saving = false;

  EventItem? get _existing => widget.event;

  @override
  void initState() {
    super.initState();
    final e = _existing;
    _titleCtrl = TextEditingController(text: e?.title ?? '');
    _date = e != null
        ? (AppDate.parseDay(e.dayKey) ?? AppDate.today())
        : (widget.initialDate ?? AppDate.today());
    _time = _parseTime(e?.time);
    _type = e?.type ?? 'Other';
    _yearly = e?.repeatsYearly ?? false;
    _reminderDays = e?.reminderDaysBefore ?? 0;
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
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 9, minute: 0),
    );
    if (picked != null) setState(() => _time = picked);
  }

  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(RoutePath.calendarPath);
    }
  }

  Future<void> _save() async {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) {
      showSnackBar(message: 'Event title is required');
      return;
    }
    setState(() => _saving = true);
    final e = _existing;
    final event = EventItem(
      id: e?.id ?? LocalDb.newId(),
      title: title,
      dayKey: AppDate.dayKey(_date),
      time: _time != null
          ? '${_time!.hour.toString().padLeft(2, '0')}:${_time!.minute.toString().padLeft(2, '0')}'
          : null,
      type: _type,
      repeatsYearly: _yearly,
      reminderDaysBefore: _reminderDays,
      createdAt: e?.createdAt ?? DateTime.now().millisecondsSinceEpoch,
    );
    await EventRepository().save(event);
    await _schedule(event);
    if (mounted) _close();
  }

  Future<void> _schedule(EventItem event) async {
    if (_reminderDays < 0 || _yearly) {
      await ReminderService.cancel('event-${event.id}');
      return;
    }
    final occ = event.nextOccurrence(AppDate.today());
    if (occ == null) return;
    await ReminderService.scheduleForDateTime(
      key: 'event-${event.id}',
      title: '${event.type}: ${event.title}',
      body: _reminderDays > 0
          ? 'Coming up in $_reminderDays day(s)'
          : 'Today: ${event.title}',
      date: occ.subtract(Duration(days: _reminderDays)),
      time: event.time,
      minutesBefore: 540, // 9 AM if no time
    );
  }

  Future<void> _delete() async {
    final e = _existing;
    if (e == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete event?'),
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
      await EventRepository().delete(e.id);
      await ReminderService.cancel('event-${e.id}');
      if (mounted) _close();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BaseWidget(
      child: Scaffold(
        appBar: AppBar(
          title: Text(_existing == null ? 'New Event' : 'Edit Event'),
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
                hintText: 'e.g. Mom\'s birthday, Final exam',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide:
                        BorderSide(color: AppColors.primarySlate100)),
              ),
            ),
            Gap(20.h),

            // type
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: EventItem.types.map((t) {
                final sel = _type == t;
                return ChoiceChip(
                  label: Text(t, style: TextStyle(fontSize: 12.sp)),
                  selected: sel,
                  onSelected: (_) => setState(() => _type = t),
                  selectedColor: AppColors.primaryTextButtonColor,
                  labelStyle: TextStyle(
                    color: sel ? Colors.white : AppColors.primarySlate600,
                  ),
                );
              }).toList(),
            ),
            Gap(20.h),

            // date
            InkWell(
              onTap: _pickDate,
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
                    Icon(Icons.calendar_today_outlined,
                        color: AppColors.primaryTextButtonColor),
                    Gap(12.w),
                    Text('Date',
                        style: interMedium.copyWith(
                            fontSize: 14.sp,
                            color: AppColors.primaryTextColor)),
                    const Spacer(),
                    Text(DateFormat('EEE, d MMM yyyy').format(_date),
                        style: interSemiBold.copyWith(
                            fontSize: 14.sp,
                            color: AppColors.primaryTextButtonColor)),
                  ],
                ),
              ),
            ),
            Gap(12.h),

            // time (optional = all day)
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
                    Text(
                      _time == null ? 'All day' : _time!.format(context),
                      style: interSemiBold.copyWith(
                          fontSize: 14.sp,
                          color: _time == null
                              ? AppColors.secondaryTextColor
                              : AppColors.primaryTextButtonColor),
                    ),
                    if (_time != null) ...[
                      Gap(8.w),
                      GestureDetector(
                        onTap: () => setState(() => _time = null),
                        child: Icon(Icons.close,
                            size: 16.sp, color: AppColors.primarySlate400),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Gap(12.h),

            // yearly repeat
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: AppColors.primarySlate100),
              ),
              child: Row(
                children: [
                  Icon(Icons.repeat,
                      color: AppColors.primaryTextButtonColor),
                  Gap(12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Repeats every year',
                            style: interMedium.copyWith(
                                fontSize: 14.sp,
                                color: AppColors.primaryTextColor)),
                        Text('For birthdays & anniversaries',
                            style: interRegular.copyWith(
                                fontSize: 11.sp,
                                color: AppColors.secondaryTextColor)),
                      ],
                    ),
                  ),
                  Switch(value: _yearly, onChanged: (v) => setState(() => _yearly = v)),
                ],
              ),
            ),
            Gap(12.h),

            // reminder
            InkWell(
              onTap: () async {
                final picked = await showModalBottomSheet<int>(
                  context: context,
                  builder: (ctx) => SafeArea(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ListTile(
                          title: const Text('No reminder'),
                          onTap: () => Navigator.pop(ctx, -1),
                        ),
                        ListTile(
                          title: const Text('On the day'),
                          onTap: () => Navigator.pop(ctx, 0),
                        ),
                        ListTile(
                          title: const Text('1 day before'),
                          onTap: () => Navigator.pop(ctx, 1),
                        ),
                        ListTile(
                          title: const Text('3 days before'),
                          onTap: () => Navigator.pop(ctx, 3),
                        ),
                        ListTile(
                          title: const Text('1 week before'),
                          onTap: () => Navigator.pop(ctx, 7),
                        ),
                      ],
                    ),
                  ),
                );
                if (picked != null) setState(() => _reminderDays = picked);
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
                      _reminderDays < 0
                          ? 'None'
                          : _reminderDays == 0
                              ? 'On the day'
                              : _reminderDays == 1
                                  ? '1 day before'
                                  : _reminderDays == 3
                                      ? '3 days before'
                                      : '1 week before',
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
