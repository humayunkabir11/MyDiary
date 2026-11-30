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
import 'package:my_drivly/features/diary/data/models/diary_entry.dart';
import 'package:my_drivly/features/diary/data/repositories/diary_repository.dart';

class DiaryPage extends StatefulWidget {
  const DiaryPage({super.key});

  @override
  State<DiaryPage> createState() => _DiaryPageState();
}

class _DiaryPageState extends State<DiaryPage> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  String _category = 'All';

  static const _categories = [
    'All', 'Personal', 'Work', 'Study', 'Family', 'Health', 'Travel', 'Other'
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BaseWidget(
      child: Scaffold(
        appBar: AppBar(title: const Text('Diary')),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => context.pushNamed(RoutePath.diaryEditor,
              extra: {'dayKey': AppDate.dayKey(AppDate.today())}),
          icon: const Icon(Icons.edit_note),
          label: const Text('Write'),
        ),
        body: StreamBuilder<List<DiaryEntry>>(
          stream: DiaryRepository().watchAll(),
          builder: (context, snap) {
            var entries = snap.data ?? [];
            if (_query.isNotEmpty) {
              entries = entries
                  .where((e) =>
                      e.content.toLowerCase().contains(_query.toLowerCase()) ||
                      e.category.toLowerCase().contains(_query.toLowerCase()))
                  .toList();
            }
            if (_category != 'All') {
              entries = entries.where((e) => e.category == _category).toList();
            }

            return Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: (v) => setState(() => _query = v),
                    decoration: InputDecoration(
                      hintText: 'Search diary...',
                      prefixIcon: const Icon(Icons.search),
                      isDense: true,
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide:
                            BorderSide(color: AppColors.primarySlate100),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide:
                            BorderSide(color: AppColors.primarySlate100),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 44.h,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                    itemCount: _categories.length,
                    separatorBuilder: (_, __) => Gap(8.w),
                    itemBuilder: (context, i) {
                      final c = _categories[i];
                      final sel = c == _category;
                      return ChoiceChip(
                        label: Text(c),
                        selected: sel,
                        onSelected: (_) => setState(() => _category = c),
                        selectedColor: AppColors.primaryTextButtonColor,
                        labelStyle: interMedium.copyWith(
                          fontSize: 12.sp,
                          color: sel ? Colors.white : AppColors.primarySlate600,
                        ),
                      );
                    },
                  ),
                ),
                Expanded(
                  child: entries.isEmpty
                      ? AppEmptyState(
                          icon: Icons.menu_book_outlined,
                          message: snap.hasData
                              ? 'No diary entries found'
                              : 'Loading...',
                          actionLabel: 'Write today\'s entry',
                          onAction: () => context.pushNamed(RoutePath.diaryEditor,
                              extra: {'dayKey': AppDate.dayKey(AppDate.today())}),
                        )
                      : ListView.builder(
                          padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 90.h),
                          itemCount: entries.length,
                          itemBuilder: (context, i) =>
                              _DiaryTile(entry: entries[i]),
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

class _DiaryTile extends StatelessWidget {
  final DiaryEntry entry;
  const _DiaryTile({required this.entry});

  @override
  Widget build(BuildContext context) {
    final date = AppDate.parseDay(entry.dayKey) ?? DateTime.now();
    final isToday = AppDate.dayKey(date) == AppDate.dayKey(AppDate.today());

    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: AppCard(
        onTap: () => context.pushNamed(RoutePath.diaryEditor, extra: entry),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  isToday ? 'Today' : DateFormat('EEEE, d MMM yyyy').format(date),
                  style: interSemiBold.copyWith(
                    fontSize: 13.sp,
                    color: AppColors.primaryTextButtonColor,
                  ),
                ),
                const Spacer(),
                AppChip(
                  label: entry.category,
                  color: AppColors.indigo500,
                ),
                if (entry.isFavorite) ...[
                  Gap(6.w),
                  Icon(Icons.favorite, size: 14.sp, color: Colors.red.shade300),
                ],
              ],
            ),
            if (entry.mood.isNotEmpty) ...[
              Gap(6.h),
              Text(entry.mood,
                  style: TextStyle(fontSize: 20.sp)),
            ],
            Gap(6.h),
            Text(
              entry.content,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: interRegular.copyWith(
                fontSize: 14.sp,
                color: AppColors.primaryTextColor,
                height: 1.4,
              ),
            ),
            if (entry.imagePaths.isNotEmpty) ...[
              Gap(8.h),
              Row(
                children: [
                  Icon(Icons.image_outlined,
                      size: 14.sp, color: AppColors.primarySlate400),
                  Gap(4.w),
                  Text('${entry.imagePaths.length} photo(s)',
                      style: interRegular.copyWith(
                        fontSize: 12.sp,
                        color: AppColors.secondaryTextColor,
                      )),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
