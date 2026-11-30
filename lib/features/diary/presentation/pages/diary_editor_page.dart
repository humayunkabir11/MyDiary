import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:my_drivly/core/common/widgets/base_widget.dart';
import 'package:my_drivly/core/config/color/app_colors.dart';
import 'package:my_drivly/core/config/routes/route_path.dart';
import 'package:my_drivly/core/config/theme/style.dart';
import 'package:my_drivly/core/utils/app_date.dart';
import 'package:my_drivly/core/storage/local_db.dart';
import 'package:my_drivly/core/utils/show_snackbar.dart';
import 'package:my_drivly/features/diary/data/models/diary_entry.dart';
import 'package:my_drivly/features/diary/data/repositories/diary_repository.dart';

class DiaryEditorPage extends StatefulWidget {
  final DiaryEntry? entry;
  final String? dayKey;

  const DiaryEditorPage({super.key, this.entry, this.dayKey});

  @override
  State<DiaryEditorPage> createState() => _DiaryEditorPageState();
}

class _DiaryEditorPageState extends State<DiaryEditorPage> {
  late final TextEditingController _contentCtrl;
  late DateTime _date;
  String _mood = '';
  String _category = 'Personal';
  bool _favorite = false;
  late List<String> _images;
  bool _saving = false;

  static const _moods = [
    ('😊', 'Great'),
    ('🙂', 'Good'),
    ('😐', 'Okay'),
    ('😔', 'Low'),
    ('😤', 'Angry'),
  ];

  static const _categories = [
    'Personal', 'Work', 'Study', 'Family', 'Health', 'Travel', 'Other'
  ];

  DiaryEntry? get _existing => widget.entry;

  @override
  void initState() {
    super.initState();
    final e = _existing;
    _contentCtrl = TextEditingController(text: e?.content ?? '');
    _date = e != null
        ? (AppDate.parseDay(e.dayKey) ?? AppDate.today())
        : (AppDate.parseDay(widget.dayKey) ?? AppDate.today());
    _mood = e?.mood ?? '';
    _category = e?.category ?? 'Personal';
    _favorite = e?.isFavorite ?? false;
    _images = List.of(e?.imagePaths ?? []);
  }

  @override
  void dispose() {
    _contentCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    try {
      final picker = ImagePicker();
      final files = await picker.pickMultiImage(imageQuality: 80);
      if (files.isNotEmpty) {
        setState(() => _images.addAll(files.map((f) => f.path)));
      }
    } catch (_) {}
  }

  Future<void> _save() async {
    final content = _contentCtrl.text.trim();
    if (content.isEmpty && _images.isEmpty) {
      showSnackBar(message: 'Write something first');
      return;
    }
    setState(() => _saving = true);
    final now = DateTime.now().millisecondsSinceEpoch;
    final toSave = DiaryEntry(
      id: _existing?.id ?? LocalDb.newId(),
      dayKey: AppDate.dayKey(_date),
      content: content,
      mood: _mood,
      category: _category,
      imagePaths: _images,
      isFavorite: _favorite,
      createdAt: _existing?.createdAt ?? now,
      updatedAt: now,
    );
    await DiaryRepository().save(toSave);
    if (mounted) {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(RoutePath.diaryPath);
      }
    }
  }

  Future<void> _delete() async {
    final e = _existing;
    if (e == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete entry?'),
        content: const Text('This diary entry will be permanently deleted.'),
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
      await DiaryRepository().delete(e.id);
      if (mounted) {
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(RoutePath.diaryPath);
        }
      }
    }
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

  @override
  Widget build(BuildContext context) {
    return BaseWidget(
      child: Scaffold(
        appBar: AppBar(
          title: Text(_existing == null ? 'New Entry' : 'Edit Entry'),
          actions: [
            if (_existing != null)
              IconButton(
                icon: Icon(
                  _favorite ? Icons.favorite : Icons.favorite_border,
                  color: _favorite ? Colors.red : null,
                ),
                onPressed: () => setState(() => _favorite = !_favorite),
              ),
            if (_existing != null)
              IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: _delete,
              ),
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
            // date + category row
            Row(
              children: [
                InkWell(
                  onTap: _pickDate,
                  borderRadius: BorderRadius.circular(10.r),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                        horizontal: 12.w, vertical: 8.h),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10.r),
                      border: Border.all(color: AppColors.primarySlate100),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.calendar_today_outlined,
                            size: 16.sp, color: AppColors.primarySlate500),
                        Gap(8.w),
                        Text(
                          DateFormat('EEE, d MMM yyyy').format(_date),
                          style: interMedium.copyWith(fontSize: 13.sp),
                        ),
                      ],
                    ),
                  ),
                ),
                Gap(10.w),
                Expanded(
                  child: SizedBox(
                    height: 38.h,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: _categories
                          .map((c) => Padding(
                                padding: EdgeInsets.only(right: 8.w),
                                child: ChoiceChip(
                                  label: Text(c,
                                      style: TextStyle(fontSize: 12.sp)),
                                  selected: _category == c,
                                  onSelected: (_) =>
                                      setState(() => _category = c),
                                  selectedColor:
                                      AppColors.primaryTextButtonColor,
                                  labelStyle: TextStyle(
                                    color: _category == c
                                        ? Colors.white
                                        : AppColors.primarySlate600,
                                  ),
                                ),
                              ))
                          .toList(),
                    ),
                  ),
                ),
              ],
            ),
            Gap(14.h),

            // mood
            Text('How did you feel?',
                style: interMedium.copyWith(
                    fontSize: 13.sp, color: AppColors.secondaryTextColor)),
            Gap(8.h),
            Wrap(
              spacing: 8.w,
              children: _moods.map((m) {
                final sel = _mood == m.$2;
                return InkWell(
                  onTap: () => setState(() => _mood = sel ? '' : m.$2),
                  borderRadius: BorderRadius.circular(20.r),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                        horizontal: 12.w, vertical: 6.h),
                    decoration: BoxDecoration(
                      color: sel
                          ? AppColors.indigo25
                          : Colors.white,
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(
                        color: sel
                            ? AppColors.indigo500
                            : AppColors.primarySlate100,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(m.$1, style: TextStyle(fontSize: 16.sp)),
                        Gap(4.w),
                        Text(m.$2,
                            style: interMedium.copyWith(
                                fontSize: 12.sp,
                                color: AppColors.primaryTextColor)),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            Gap(16.h),

            // content
            TextField(
              controller: _contentCtrl,
              maxLines: null,
              minLines: 8,
              textCapitalization: TextCapitalization.sentences,
              style: interRegular.copyWith(
                  fontSize: 15.sp, color: AppColors.primaryTextColor),
              decoration: InputDecoration(
                hintText:
                    'Dear diary, today I...',
                hintStyle: interRegular.copyWith(
                    fontSize: 15.sp,
                    color: AppColors.primarySlate300),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14.r),
                  borderSide:
                      BorderSide(color: AppColors.primarySlate100),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14.r),
                  borderSide:
                      BorderSide(color: AppColors.primarySlate100),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14.r),
                  borderSide: BorderSide(
                      color: AppColors.primaryTextButtonColor),
                ),
              ),
            ),
            Gap(16.h),

            // images
            Wrap(
              spacing: 10.w,
              runSpacing: 10.h,
              children: [
                ..._images.asMap().entries.map((e) => Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12.r),
                          child: Image.file(
                            File(e.value),
                            width: 90.w,
                            height: 90.w,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              width: 90.w,
                              height: 90.w,
                              color: AppColors.primarySlate100,
                              child: Icon(Icons.broken_image_outlined),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 2,
                          right: 2,
                          child: GestureDetector(
                            onTap: () => setState(() => _images.removeAt(e.key)),
                            child: Container(
                              decoration: const BoxDecoration(
                                color: Colors.black54,
                                shape: BoxShape.circle,
                              ),
                              padding: EdgeInsets.all(2.w),
                              child: Icon(Icons.close,
                                  size: 12.sp, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    )),
                InkWell(
                  onTap: _pickImages,
                  borderRadius: BorderRadius.circular(12.r),
                  child: Container(
                    width: 90.w,
                    height: 90.w,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                          color: AppColors.primarySlate200,
                          style: BorderStyle.solid),
                    ),
                    child: Icon(Icons.add_photo_alternate_outlined,
                        size: 28.sp, color: AppColors.primarySlate400),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
