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
import 'package:my_drivly/features/routine/data/models/routine_item.dart';
import 'package:my_drivly/features/routine/data/repositories/routine_repository.dart';

class RoutinesPage extends StatelessWidget {
  const RoutinesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseWidget(
      child: Scaffold(
        appBar: AppBar(title: const Text('My Routines')),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => context.pushNamed(RoutePath.routineEditor,
              extra: RoutineRepository.newRoutine()),
          icon: const Icon(Icons.add),
          label: const Text('Add routine'),
        ),
        body: StreamBuilder<List<RoutineItem>>(
          stream: RoutineRepository().watchAll(),
          builder: (context, snap) {
            final items = snap.data ?? [];
            if (items.isEmpty) {
              return AppEmptyState(
                icon: Icons.alarm_add,
                message: snap.hasData
                    ? 'No routines yet. Build your daily schedule!'
                    : 'Loading...',
                actionLabel: 'Add a routine',
                onAction: () => context.pushNamed(RoutePath.routineEditor,
                    extra: RoutineRepository.newRoutine()),
              );
            }
            return ListView.builder(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 90.h),
              itemCount: items.length,
              itemBuilder: (context, i) => _RoutineCard(item: items[i]),
            );
          },
        ),
      ),
    );
  }
}

class _RoutineCard extends StatelessWidget {
  final RoutineItem item;
  const _RoutineCard({required this.item});

  String _daysLabel() {
    if (item.days.isEmpty) return 'Every day';
    if (item.days.length == 7) return 'Every day';
    const names = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final sorted = [...item.days]..sort();
    return sorted.map((d) => names[d - 1]).join(' ');
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: AppCard(
        onTap: () =>
            context.pushNamed(RoutePath.routineEditor, extra: item),
        child: Row(
          children: [
            Container(
              width: 52.w,
              padding: EdgeInsets.symmetric(vertical: 8.h),
              decoration: BoxDecoration(
                color: item.isActive
                    ? AppColors.indigo25
                    : AppColors.primarySlate50,
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Text(
                AppDate.timeOfDay(item.time),
                textAlign: TextAlign.center,
                style: interSemiBold.copyWith(
                  fontSize: 12.sp,
                  color: item.isActive
                      ? AppColors.indigo500
                      : AppColors.secondaryTextColor,
                ),
              ),
            ),
            Gap(12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title.isEmpty ? '(untitled)' : item.title,
                    style: interMedium.copyWith(
                      fontSize: 15.sp,
                      color: item.isActive
                          ? AppColors.primaryTextColor
                          : AppColors.secondaryTextColor,
                    ),
                  ),
                  Gap(3.h),
                  Text(
                    _daysLabel(),
                    style: interRegular.copyWith(
                      fontSize: 12.sp,
                      color: AppColors.secondaryTextColor,
                    ),
                  ),
                ],
              ),
            ),
            Switch(
              value: item.isActive,
              onChanged: (v) => RoutineRepository()
                  .save(item.copyWith(isActive: v)),
            ),
          ],
        ),
      ),
    );
  }
}
