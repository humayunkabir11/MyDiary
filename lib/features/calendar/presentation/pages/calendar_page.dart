import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:my_drivly/core/common/widgets/app_widgets.dart';
import 'package:my_drivly/core/common/widgets/base_widget.dart';
import 'package:my_drivly/core/config/color/app_colors.dart';
import 'package:my_drivly/core/config/routes/route_path.dart';
import 'package:my_drivly/core/config/theme/style.dart';
import 'package:my_drivly/core/utils/app_date.dart';
import 'package:my_drivly/features/calendar/data/models/event_item.dart';
import 'package:my_drivly/features/calendar/data/repositories/event_repository.dart';
import 'package:my_drivly/features/routine/data/models/routine_item.dart';
import 'package:my_drivly/features/routine/data/repositories/routine_repository.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  late DateTime _month; // first day of displayed month
  late DateTime _selected;

  @override
  void initState() {
    super.initState();
    _selected = AppDate.today();
    _month = DateTime(_selected.year, _selected.month);
  }

  void _shiftMonth(int delta) {
    setState(() {
      _month = DateTime(_month.year, _month.month + delta);
      _selected = DateTime(_month.year, _month.month, _selected.day > 28 ? 28 : _selected.day);
    });
  }

  @override
  Widget build(BuildContext context) {
    return BaseWidget(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Calendar'),
          actions: [
            IconButton(
              icon: const Icon(Icons.alarm_add),
              tooltip: 'Routines',
              onPressed: () => context.push(RoutePath.routinesPath),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => context.pushNamed(RoutePath.eventEditor,
              extra: {'dayKey': AppDate.dayKey(_selected)}),
          icon: const Icon(Icons.add),
          label: const Text('Event'),
        ),
        body: Column(
          children: [
            // ---------- month header ----------
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
              child: Row(
                children: [
                  IconButton(
                      onPressed: () => _shiftMonth(-1),
                      icon: const Icon(Icons.chevron_left)),
                  Expanded(
                    child: Text(
                      DateFormat('MMMM yyyy').format(_month),
                      textAlign: TextAlign.center,
                      style: interBold.copyWith(
                          fontSize: 17.sp, color: AppColors.primaryTextColor),
                    ),
                  ),
                  IconButton(
                      onPressed: () => _shiftMonth(1),
                      icon: const Icon(Icons.chevron_right)),
                ],
              ),
            ),

            // ---------- weekday header ----------
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              child: Row(
                children: ['M', 'T', 'W', 'T', 'F', 'S', 'S']
                    .map((d) => Expanded(
                          child: Center(
                            child: Text(d,
                                style: interMedium.copyWith(
                                  fontSize: 12.sp,
                                  color: AppColors.secondaryTextColor,
                                )),
                          ),
                        ))
                    .toList(),
              ),
            ),
            Gap(4.h),

            // ---------- day grid ----------
            Expanded(
              flex: 2,
              child: _MonthGrid(
                month: _month,
                selected: _selected,
                onSelect: (d) => setState(() => _selected = d),
              ),
            ),

            // ---------- selected day details ----------
            Expanded(
              flex: 3,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
                ),
                child: ListView(
                  padding: EdgeInsets.all(16.w),
                  children: [
                    Text(
                      AppDate.prettyDate(_selected),
                      style: interSemiBold.copyWith(
                          fontSize: 15.sp, color: AppColors.primaryTextColor),
                    ),
                    Gap(10.h),
                    StreamBuilder<List<EventItem>>(
                      stream: EventRepository().watchAll(),
                      builder: (context, snap) {
                        final events = snap.data ?? [];
                        final todayEvents =
                            EventRepository.onDay(events, _selected);
                        if (todayEvents.isEmpty) {
                          return _DaySection(
                            icon: Icons.event_busy,
                            title: 'No events',
                          );
                        }
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SectionHeader(title: 'Events'),
                            ...todayEvents.map((e) => _EventRow(event: e)),
                          ],
                        );
                      },
                    ),
                    Gap(8.h),
                    StreamBuilder<List<RoutineItem>>(
                      stream: RoutineRepository().watchAll(),
                      builder: (context, snap) {
                        final routines = snap.data ?? [];
                        final todays = RoutineRepository.forDay(
                            routines, _selected);
                        if (todays.isEmpty) return const SizedBox.shrink();
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SectionHeader(title: 'Routines'),
                            ...todays.map((r) => Padding(
                                  padding: EdgeInsets.only(bottom: 6.h),
                                  child: Row(
                                    children: [
                                      Icon(Icons.schedule,
                                          size: 16.sp,
                                          color: AppColors.primarySlate400),
                                      Gap(8.w),
                                      Text(
                                        '${AppDate.timeOfDay(r.time)}  ${r.title}',
                                        style: interRegular.copyWith(
                                          fontSize: 13.sp,
                                          color: AppColors.primaryTextColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                )),
                          ],
                        );
                      },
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

class _MonthGrid extends StatelessWidget {
  final DateTime month;
  final DateTime selected;
  final ValueChanged<DateTime> onSelect;

  const _MonthGrid({
    required this.month,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final first = DateTime(month.year, month.month);
    // weekday of 1st: Mon=1..Sun=7 -> grid offset (Mon-first)
    final offset = (first.weekday - 1);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final today = AppDate.today();

    final cells = <Widget>[];
    for (var i = 0; i < offset; i++) {
      cells.add(const SizedBox.shrink());
    }
    for (var d = 1; d <= daysInMonth; d++) {
      final date = DateTime(month.year, month.month, d);
      final isSel = AppDate.isSameDay(date, selected);
      final isToday = AppDate.isSameDay(date, today);
      final isPast = date.isBefore(today);
      cells.add(
        InkWell(
          onTap: () => onSelect(date),
          borderRadius: BorderRadius.circular(10.r),
          child: Container(
            margin: EdgeInsets.all(3.w),
            decoration: BoxDecoration(
              color: isSel ? AppColors.primaryTextButtonColor : null,
              borderRadius: BorderRadius.circular(10.r),
              border: isToday && !isSel
                  ? Border.all(color: AppColors.primaryTextButtonColor)
                  : null,
            ),
            child: Center(
              child: Text(
                '$d',
                style: interMedium.copyWith(
                  fontSize: 13.sp,
                  color: isSel
                      ? Colors.white
                      : isPast
                          ? AppColors.primarySlate300
                          : AppColors.primaryTextColor,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return GridView.count(
      crossAxisCount: 7,
      childAspectRatio: 1,
      padding: EdgeInsets.symmetric(horizontal: 8.w),
      children: cells,
    );
  }
}

class _DaySection extends StatelessWidget {
  final IconData icon;
  final String title;
  const _DaySection({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        children: [
          Icon(icon, size: 16.sp, color: AppColors.primarySlate300),
          Gap(8.w),
          Text(title,
              style: interRegular.copyWith(
                  fontSize: 13.sp, color: AppColors.secondaryTextColor)),
        ],
      ),
    );
  }
}

class _EventRow extends StatelessWidget {
  final EventItem event;
  const _EventRow({required this.event});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: AppCard(
        onTap: () => context.pushNamed(RoutePath.eventEditor, extra: event),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        child: Row(
          children: [
            Icon(Icons.celebration_outlined,
                size: 20.sp, color: AppColors.indigo500),
            Gap(10.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(event.title,
                      style: interMedium.copyWith(
                          fontSize: 14.sp,
                          color: AppColors.primaryTextColor)),
                  Text(
                    '${event.type}${event.repeatsYearly ? ' • repeats yearly' : ''}',
                    style: interRegular.copyWith(
                      fontSize: 11.sp,
                      color: AppColors.secondaryTextColor,
                    ),
                  ),
                ],
              ),
            ),
            if (event.time != null)
              Text(AppDate.timeOfDay(event.time),
                  style: interRegular.copyWith(
                      fontSize: 12.sp,
                      color: AppColors.primaryTextButtonColor)),
          ],
        ),
      ),
    );
  }
}
