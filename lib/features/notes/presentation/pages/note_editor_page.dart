import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:my_drivly/core/common/widgets/base_widget.dart';
import 'package:my_drivly/core/config/color/app_colors.dart';
import 'package:my_drivly/core/config/routes/route_path.dart';
import 'package:my_drivly/core/config/theme/style.dart';
import 'package:my_drivly/core/storage/local_db.dart';
import 'package:my_drivly/core/utils/show_snackbar.dart';
import 'package:my_drivly/features/notes/data/models/note_item.dart';
import 'package:my_drivly/features/notes/data/repositories/note_repository.dart';

class NoteEditorPage extends StatefulWidget {
  final NoteItem? note;
  const NoteEditorPage({super.key, this.note});

  @override
  State<NoteEditorPage> createState() => _NoteEditorPageState();
}

class _NoteEditorPageState extends State<NoteEditorPage> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _contentCtrl;
  int _colorIndex = 0;
  bool _pinned = false;
  String _category = 'General';
  bool _saving = false;

  static const _categories = [
    'General', 'Ideas', 'Shopping', 'Study', 'Meeting', 'Work', 'Personal'
  ];

  NoteItem? get _existing => widget.note;

  @override
  void initState() {
    super.initState();
    final n = _existing;
    _titleCtrl = TextEditingController(text: n?.title ?? '');
    _contentCtrl = TextEditingController(text: n?.content ?? '');
    _colorIndex = n?.colorIndex ?? 0;
    _pinned = n?.isPinned ?? false;
    _category = n?.category ?? 'General';
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(RoutePath.notesPath);
    }
  }

  Future<void> _save() async {
    final content = _contentCtrl.text.trim();
    if (content.isEmpty) {
      showSnackBar(message: 'Note cannot be empty');
      return;
    }
    setState(() => _saving = true);
    final n = _existing;
    final now = DateTime.now().millisecondsSinceEpoch;
    await NoteRepository().save(NoteItem(
      id: n?.id ?? LocalDb.newId(),
      title: _titleCtrl.text.trim(),
      content: content,
      colorIndex: _colorIndex,
      isPinned: _pinned,
      category: _category,
      createdAt: n?.createdAt ?? now,
      updatedAt: now,
    ));
    if (mounted) _close();
  }

  Future<void> _delete() async {
    final n = _existing;
    if (n == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete note?'),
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
      await NoteRepository().delete(n.id);
      if (mounted) _close();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BaseWidget(
      child: Scaffold(
        appBar: AppBar(
          title: Text(_existing == null ? 'New Note' : 'Edit Note'),
          actions: [
            IconButton(
              icon: Icon(
                _pinned ? Icons.push_pin : Icons.push_pin_outlined,
                color: _pinned ? AppColors.warning500 : null,
              ),
              onPressed: () => setState(() => _pinned = !_pinned),
            ),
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
              style: interSemiBold.copyWith(
                  fontSize: 18.sp, color: AppColors.primaryTextColor),
              decoration: InputDecoration(
                hintText: 'Title',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide:
                        BorderSide(color: AppColors.primarySlate100)),
              ),
            ),
            Gap(12.h),
            TextField(
              controller: _contentCtrl,
              maxLines: null,
              minLines: 10,
              style: interRegular.copyWith(
                  fontSize: 14.sp, color: AppColors.primaryTextColor),
              decoration: InputDecoration(
                hintText: 'Write your note...',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide:
                      BorderSide(color: AppColors.primarySlate100),
                ),
              ),
            ),
            Gap(16.h),
            Text('Color',
                style: interMedium.copyWith(
                    fontSize: 13.sp, color: AppColors.secondaryTextColor)),
            Gap(8.h),
            Wrap(
              spacing: 10.w,
              children: List.generate(NoteItem.palette.length, (i) {
                final sel = _colorIndex == i;
                return GestureDetector(
                  onTap: () => setState(() => _colorIndex = i),
                  child: Container(
                    width: 36.w,
                    height: 36.w,
                    decoration: BoxDecoration(
                      color: Color(NoteItem.palette[i]),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: sel
                            ? AppColors.primaryTextButtonColor
                            : AppColors.primarySlate200,
                        width: sel ? 2.5 : 1,
                      ),
                    ),
                  ),
                );
              }),
            ),
            Gap(16.h),
            Text('Category',
                style: interMedium.copyWith(
                    fontSize: 13.sp, color: AppColors.secondaryTextColor)),
            Gap(8.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: _categories
                  .map((c) => ChoiceChip(
                        label: Text(c, style: TextStyle(fontSize: 12.sp)),
                        selected: _category == c,
                        onSelected: (_) => setState(() => _category = c),
                        selectedColor: AppColors.primaryTextButtonColor,
                        labelStyle: TextStyle(
                          color: _category == c
                              ? Colors.white
                              : AppColors.primarySlate600,
                        ),
                      ))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}
