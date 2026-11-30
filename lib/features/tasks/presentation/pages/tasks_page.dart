import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:my_drivly/core/common/widgets/app_widgets.dart';
import 'package:my_drivly/core/common/widgets/base_widget.dart';
import 'package:my_drivly/core/config/color/app_colors.dart';
import 'package:my_drivly/core/config/routes/route_path.dart';
import 'package:my_drivly/core/config/theme/style.dart';
import 'package:my_drivly/core/utils/app_date.dart';
import 'package:my_drivly/features/tasks/data/models/task_item.dart';
import 'package:my_drivly/features/tasks/data/repositories/task_repository.dart';

class TasksPage extends StatefulWidget {
  const TasksPage({super.key});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  int _filter = 0; // 0 all, 1 pending, 2 done, 3 overdue

  static const _filters = ['All', 'Pending', 'Done', 'Overdue'];

  Color _priorityColor(int p) => switch (p) {
        0 => AppColors.primarySlate400,
        1 => AppColors.primaryTextButtonColor,
        2 => AppColors.warning500,
        _ => AppColors.primaryError400,
      };

  @override
  Widget build(BuildContext context) {
    final todayKey = AppDate.dayKey(AppDate.today());
    return BaseWidget(
      child: Scaffold(
        appBar: AppBar(title: const Text('Tasks')),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => context.pushNamed(RoutePath.taskEditor),
          icon: const Icon(Icons.add_task),
          label: const Text('Add task'),
        ),
        body: StreamBuilder<List<TaskItem>>(
          stream: TaskRepository().watchAll(),
          builder: (context, snap) {
            var tasks = snap.data ?? [];
            switch (_filter) {
              case 1:
                tasks = tasks.where((t) => !t.isDone).toList();
              case 2:
                tasks = tasks.where((t) => t.isDone).toList();
              case 3:
                tasks = tasks
                    .where((t) =>
                        !t.isDone &&
                        t.dueDayKey != null &&
                        t.dueDayKey!.compareTo(todayKey) < 0)
                    .toList();
            }
            return Column(
              children: [
                SizedBox(
                  height: 46.h,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding:
                        EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                    itemCount: _filters.length,
                    separatorBuilder: (_, __) => Gap(8.w),
                    itemBuilder: (context, i) {
                      final sel = i == _filter;
                      return ChoiceChip(
                        label: Text(_filters[i]),
                        selected: sel,
                        onSelected: (_) => setState(() => _filter = i),
                        selectedColor: AppColors.primaryTextButtonColor,
                        labelStyle: interMedium.copyWith(
                          fontSize: 12.sp,
                          color:
                              sel ? Colors.white : AppColors.primarySlate600,
                        ),
                      );
                    },
                  ),
                ),
                Expanded(
                  child: tasks.isEmpty
                      ? AppEmptyState(
                          icon: Icons.task_alt,
                          message: snap.hasData
                              ? 'No tasks here'
                              : 'Loading...',
                          actionLabel: 'Add a task',
                          onAction: () =>
                              context.pushNamed(RoutePath.taskEditor),
                        )
                      : ListView.builder(
                          padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 90.h),
                          itemCount: tasks.length,
                          itemBuilder: (context, i) => _TaskTile(
                            task: tasks[i],
                            priorityColor: _priorityColor(tasks[i].priority),
                          ),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _TaskTile extends StatelessWidget {
  final TaskItem task;
  final Color priorityColor;

  const _TaskTile({required this.task, required this.priorityColor});

  @override
  Widget build(BuildContext context) {
    final overdue = AppDate.isOverdue(task.dueDayKey) && !task.isDone;
    final dueToday = task.dueDayKey == AppDate.dayKey(AppDate.today());

    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: AppCard(
        onTap: () => context.pushNamed(RoutePath.taskEditor, extra: task),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(top: 2.h),
              child: GestureDetector(
                onTap: () => TaskRepository().toggleDone(task),
                child: Icon(
                  task.isDone
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  size: 24.sp,
                  color: task.isDone
                      ? AppColors.greenColor400
                      : priorityColor,
                ),
              ),
            ),
            Gap(12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title.isEmpty ? '(untitled)' : task.title,
                    style: interMedium.copyWith(
                      fontSize: 15.sp,
                      color: task.isDone
                          ? AppColors.secondaryTextColor
                          : AppColors.primaryTextColor,
                      decoration:
                          task.isDone ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  if (task.notes.isNotEmpty) ...[
                    Gap(3.h),
                    Text(
                      task.notes,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: interRegular.copyWith(
                        fontSize: 12.sp,
                        color: AppColors.secondaryTextColor,
                      ),
                    ),
                  ],
                  Gap(6.h),
                  Wrap(
                    spacing: 6.w,
                    runSpacing: 4.h,
                    children: [
                      AppChip(
                        label: TaskItem.priorityNames[task.priority],
                        color: priorityColor,
                      ),
                      if (task.dueDayKey != null)
                        AppChip(
                          label: dueToday
                              ? 'Today${task.dueTime != null ? ' ${AppDate.timeOfDay(task.dueTime)}' : ''}'
                              : AppDate.shortDate(
                                      AppDate.parseDay(task.dueDayKey) ??
                                          DateTime.now()) +
                                  (task.dueTime != null
                                      ? ' ${AppDate.timeOfDay(task.dueTime)}'
                                      : ''),
                          color: overdue
                              ? AppColors.primaryError400
                              : AppColors.primarySlate500,
                          icon: overdue
                              ? Icons.warning_amber_rounded
                              : Icons.schedule,
                        ),
                      if (task.hasSubtasks)
                        AppChip(
                          label:
                              '${task.completedSubtasks}/${task.subtasks.length} steps',
                          color: AppColors.indigo500,
                        ),
                    ],
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right,
                size: 20.sp, color: AppColors.primarySlate300),
          ],
        ),
      ),
    );
  }
}
