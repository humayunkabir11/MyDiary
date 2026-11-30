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
import 'package:my_drivly/features/diary/data/models/diary_entry.dart';
import 'package:my_drivly/features/diary/data/repositories/diary_repository.dart';
import 'package:my_drivly/features/notes/data/models/note_item.dart';
import 'package:my_drivly/features/notes/data/repositories/note_repository.dart';
import 'package:my_drivly/features/routine/data/models/routine_item.dart';
import 'package:my_drivly/features/routine/data/repositories/routine_repository.dart';
import 'package:my_drivly/features/tasks/data/models/task_item.dart';
import 'package:my_drivly/features/tasks/data/repositories/task_repository.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final todayKey = AppDate.dayKey(AppDate.today());

    return BaseWidget(
      child: Scaffold(
        body: SafeArea(
          child: RefreshIndicator(
            onRefresh: () async {},
            child: ListView(
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
              children: [
                // ---------- header ----------
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${AppDate.greeting()},',
                            style: interRegular.copyWith(
                              fontSize: 14.sp,
                              color: AppColors.secondaryTextColor,
                            ),
                          ),
                          Gap(2.h),
                          Text(
                            AppDate.prettyDate(now),
                            style: interBold.copyWith(
                              fontSize: 20.sp,
                              color: AppColors.primaryTextColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _QuickAction(
                      icon: Icons.edit_note,
                      label: 'Diary',
                      onTap: () => context.pushNamed(RoutePath.diaryEditor,
                          extra: {'dayKey': todayKey}),
                    ),
                    Gap(8.w),
                    _QuickAction(
                      icon: Icons.add_task,
                      label: 'Task',
                      onTap: () =>
                          context.pushNamed(RoutePath.taskEditor),
                    ),
                    Gap(8.w),
                    _QuickAction(
                      icon: Icons.note_add_outlined,
                      label: 'Note',
                      onTap: () => context.pushNamed(RoutePath.noteEditor),
                    ),
                  ],
                ),
                Gap(16.h),

                // ---------- today's routine ----------
                StreamBuilder<List<RoutineItem>>(
                  stream: RoutineRepository().watchAll(),
                  builder: (context, snap) {
                    final todays = snap.hasData
                        ? RoutineRepository.forDay(snap.data!, AppDate.today())
                        : <RoutineItem>[];
                    if (todays.isEmpty && !(snap.hasData)) {
                      return const SizedBox.shrink();
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SectionHeader(
                          title: "Today's Routine",
                          trailing: Text(
                            '${todays.length} items',
                            style: interRegular.copyWith(
                              fontSize: 12.sp,
                              color: AppColors.secondaryTextColor,
                            ),
                          ),
                          onTap: () => context.push(RoutePath.routinesPath),
                        ),
                        if (todays.isEmpty)
                          AppCard(
                            child: Text(
                              'No routines scheduled for today. Add one!',
                              style: interRegular.copyWith(
                                fontSize: 13.sp,
                                color: AppColors.secondaryTextColor,
                              ),
                            ),
                          )
                        else
                          ...todays.take(4).map(
                                (r) => _RoutineTile(routine: r),
                              ),
                      ],
                    );
                  },
                ),
                Gap(12.h),

                // ---------- tasks summary ----------
                StreamBuilder<List<TaskItem>>(
                  stream: TaskRepository().watchAll(),
                  builder: (context, snap) {
                    final tasks = snap.data ?? [];
                    final pending =
                        tasks.where((t) => !t.isDone).toList();
                    final dueToday = pending
                        .where((t) => t.dueDayKey == todayKey)
                        .toList();
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SectionHeader(
                          title: 'Tasks',
                          onTap: () => context.go(RoutePath.tasksPath),
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: _StatCard(
                                icon: Icons.pending_actions_outlined,
                                label: 'Pending',
                                value: '${pending.length}',
                                color: AppColors.warning500,
                              ),
                            ),
                            Gap(10.w),
                            Expanded(
                              child: _StatCard(
                                icon: Icons.event_available_outlined,
                                label: 'Due today',
                                value: '${dueToday.length}',
                                color: AppColors.primaryTextButtonColor,
                              ),
                            ),
                            Gap(10.w),
                            Expanded(
                              child: _StatCard(
                                icon: Icons.task_alt,
                                label: 'Done',
                                value: '${tasks.length - pending.length}',
                                color: AppColors.greenColor400,
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
                Gap(12.h),

                // ---------- upcoming events ----------
                StreamBuilder<List<EventItem>>(
                  stream: EventRepository().watchAll(),
                  builder: (context, snap) {
                    final events = snap.data ?? [];
                    final upcoming = EventRepository.upcoming(events);
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SectionHeader(
                          title: 'Upcoming Events',
                          onTap: () => context.go(RoutePath.calendarPath),
                        ),
                        if (upcoming.isEmpty)
                          AppCard(
                            child: Text(
                              'No upcoming events. Birthdays, exams, appointments — add them here.',
                              style: interRegular.copyWith(
                                fontSize: 13.sp,
                                color: AppColors.secondaryTextColor,
                              ),
                            ),
                          )
                        else
                          ...upcoming.map((e) => _EventTile(event: e)),
                      ],
                    );
                  },
                ),
                Gap(12.h),

                // ---------- today's diary ----------
                StreamBuilder<List<DiaryEntry>>(
                  stream: DiaryRepository().watchAll(),
                  builder: (context, snap) {
                    final entries = snap.data ?? [];
                    final todayEntry = entries
                        .where((e) => e.dayKey == todayKey)
                        .firstOrNull;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SectionHeader(
                          title: "Today's Diary",
                          onTap: () => context.go(RoutePath.diaryPath),
                        ),
                        AppCard(
                          onTap: () => context.pushNamed(RoutePath.diaryEditor,
                              extra: {'dayKey': todayKey}),
                          child: todayEntry == null
                              ? Row(
                                  children: [
                                    Icon(Icons.edit_note,
                                        color: AppColors.primarySlate400),
                                    Gap(10.w),
                                    Expanded(
                                      child: Text(
                                        'Write about your day...',
                                        style: interRegular.copyWith(
                                          fontSize: 14.sp,
                                          color: AppColors.secondaryTextColor,
                                        ),
                                      ),
                                    ),
                                    Icon(Icons.chevron_right,
                                        color: AppColors.primarySlate300),
                                  ],
                                )
                              : Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        if (todayEntry.mood.isNotEmpty)
                                          Text(todayEntry.mood,
                                              style: interMedium.copyWith(
                                                  fontSize: 18.sp)),
                                        Gap(8.w),
                                        AppChip(
                                          label: todayEntry.category,
                                          color:
                                              AppColors.primaryTextButtonColor,
                                        ),
                                        const Spacer(),
                                        if (todayEntry.isFavorite)
                                          Icon(Icons.favorite,
                                              size: 16.sp,
                                              color: Colors.red.shade300),
                                      ],
                                    ),
                                    Gap(8.h),
                                    Text(
                                      todayEntry.content,
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                      style: interRegular.copyWith(
                                        fontSize: 14.sp,
                                        color: AppColors.primaryTextColor,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ],
                    );
                  },
                ),
                Gap(12.h),

                // ---------- recent notes ----------
                StreamBuilder<List<NoteItem>>(
                  stream: NoteRepository().watchAll(),
                  builder: (context, snap) {
                    final notes = (snap.data ?? []).take(3).toList();
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SectionHeader(
                          title: 'Recent Notes',
                          onTap: () => context.go(RoutePath.notesPath),
                        ),
                        if (notes.isEmpty)
                          AppCard(
                            child: Text(
                              'Jot down ideas, lists and reminders.',
                              style: interRegular.copyWith(
                                fontSize: 13.sp,
                                color: AppColors.secondaryTextColor,
                              ),
                            ),
                          )
                        else
                          ...notes.map((n) => AppCard(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 14.w, vertical: 10.h),
                                child: Row(
                                  children: [
                                    if (n.isPinned)
                                      Padding(
                                        padding: EdgeInsets.only(right: 6.w),
                                        child: Icon(Icons.push_pin,
                                            size: 14.sp,
                                            color: AppColors.warning500),
                                      ),
                                    Expanded(
                                      child: Text(
                                        n.title.isEmpty
                                            ? n.content
                                            : n.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: interMedium.copyWith(
                                          fontSize: 13.sp,
                                          color: AppColors.primaryTextColor,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      DateFormat('d MMM')
                                          .format(
                                              DateTime.fromMillisecondsSinceEpoch(
                                                  n.updatedAt)),
                                      style: interRegular.copyWith(
                                        fontSize: 11.sp,
                                        color: AppColors.secondaryTextColor,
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
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: AppColors.primarySlate50,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Column(
          children: [
            Icon(icon, size: 20.sp, color: AppColors.primaryTextButtonColor),
            Gap(2.h),
            Text(label,
                style: interMedium.copyWith(
                    fontSize: 10.sp, color: AppColors.primarySlate600)),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        children: [
          Icon(icon, color: color, size: 22.sp),
          Gap(4.h),
          Text(value,
              style: interBold.copyWith(
                  fontSize: 18.sp, color: AppColors.primaryTextColor)),
          Text(label,
              style: interRegular.copyWith(
                  fontSize: 11.sp, color: AppColors.secondaryTextColor)),
        ],
      ),
    );
  }
}

class _RoutineTile extends StatefulWidget {
  final RoutineItem routine;
  const _RoutineTile({required this.routine});

  @override
  State<_RoutineTile> createState() => _RoutineTileState();
}

class _RoutineTileState extends State<_RoutineTile> {
  bool _done = false;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final done = await RoutineRepository.isCompleted(
        widget.routine.id, AppDate.today());
    if (mounted) setState(() { _done = done; _loaded = true; });
  }

  Future<void> _toggle() async {
    final next = !_done;
    setState(() => _done = next);
    await RoutineRepository.setCompleted(
        widget.routine.id, AppDate.today(), next);
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.routine;
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: AppCard(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        child: Row(
          children: [
            SizedBox(
              width: 56.w,
              child: Text(
                AppDate.timeOfDay(r.time),
                style: interMedium.copyWith(
                  fontSize: 12.sp,
                  color: AppColors.primaryTextButtonColor,
                ),
              ),
            ),
            Expanded(
              child: Text(
                r.title,
                style: interRegular.copyWith(
                  fontSize: 14.sp,
                  color: _done
                      ? AppColors.secondaryTextColor
                      : AppColors.primaryTextColor,
                  decoration: _done ? TextDecoration.lineThrough : null,
                ),
              ),
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: _loaded ? _toggle : null,
              icon: Icon(
                _done ? Icons.check_circle : Icons.radio_button_unchecked,
                color: _done
                    ? AppColors.greenColor400
                    : AppColors.primarySlate300,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EventTile extends StatelessWidget {
  final EventItem event;
  const _EventTile({required this.event});

  @override
  Widget build(BuildContext context) {
    final occ = event.nextOccurrence(AppDate.today());
    final when = occ == null
        ? ''
        : occ.year == AppDate.today().year
            ? DateFormat('d MMM').format(occ)
            : AppDate.shortDate(occ);
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: AppCard(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        child: Row(
          children: [
            Container(
              width: 38.w,
              height: 38.w,
              decoration: BoxDecoration(
                color: AppColors.indigo25,
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(Icons.celebration_outlined,
                  size: 18.sp, color: AppColors.indigo500),
            ),
            Gap(10.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(event.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: interMedium.copyWith(
                          fontSize: 14.sp,
                          color: AppColors.primaryTextColor)),
                  Text(
                    [event.type, when, if (event.time != null) AppDate.timeOfDay(event.time)]
                        .where((s) => s.isNotEmpty)
                        .join(' • '),
                    style: interRegular.copyWith(
                      fontSize: 12.sp,
                      color: AppColors.secondaryTextColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
