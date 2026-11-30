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
import 'package:my_drivly/features/notes/data/models/note_item.dart';
import 'package:my_drivly/features/notes/data/repositories/note_repository.dart';

class NotesPage extends StatefulWidget {
  const NotesPage({super.key});

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BaseWidget(
      child: Scaffold(
        appBar: AppBar(title: const Text('Notes')),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => context.pushNamed(RoutePath.noteEditor),
          icon: const Icon(Icons.note_add_outlined),
          label: const Text('New note'),
        ),
        body: StreamBuilder<List<NoteItem>>(
          stream: NoteRepository().watchAll(),
          builder: (context, snap) {
            var notes = snap.data ?? [];
            if (_query.isNotEmpty) {
              notes = notes
                  .where((n) =>
                      n.title.toLowerCase().contains(_query.toLowerCase()) ||
                      n.content.toLowerCase().contains(_query.toLowerCase()))
                  .toList();
            }
            return Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: (v) => setState(() => _query = v),
                    decoration: InputDecoration(
                      hintText: 'Search notes...',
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
                Expanded(
                  child: notes.isEmpty
                      ? AppEmptyState(
                          icon: Icons.sticky_note_2_outlined,
                          message: snap.hasData
                              ? 'No notes found'
                              : 'Loading...',
                          actionLabel: 'Create a note',
                          onAction: () =>
                              context.pushNamed(RoutePath.noteEditor),
                        )
                      : GridView.builder(
                          padding: EdgeInsets.fromLTRB(
                              16.w, 12.h, 16.w, 90.h),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 10.h,
                            crossAxisSpacing: 10.w,
                            childAspectRatio: 0.85,
                          ),
                          itemCount: notes.length,
                          itemBuilder: (context, i) =>
                              _NoteTile(note: notes[i]),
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

class _NoteTile extends StatelessWidget {
  final NoteItem note;
  const _NoteTile({required this.note});

  Color get _bg {
    final c = NoteItem.palette[
        note.colorIndex.clamp(0, NoteItem.palette.length - 1)];
    return Color(c);
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _bg,
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        onTap: () => context.pushNamed(RoutePath.noteEditor, extra: note),
        borderRadius: BorderRadius.circular(14.r),
        child: Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: AppColors.primarySlate100.withOpacity(0.5)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (note.isPinned)
                    Icon(Icons.push_pin,
                        size: 14.sp, color: AppColors.warning500),
                  if (note.isPinned) Gap(4.w),
                  Expanded(
                    child: Text(
                      note.title.isEmpty ? 'Untitled' : note.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: interSemiBold.copyWith(
                        fontSize: 14.sp,
                        color: AppColors.primaryTextColor,
                      ),
                    ),
                  ),
                ],
              ),
              Gap(6.h),
              Expanded(
                child: Text(
                  note.content,
                  maxLines: 8,
                  overflow: TextOverflow.ellipsis,
                  style: interRegular.copyWith(
                    fontSize: 12.sp,
                    color: AppColors.primarySlate700,
                    height: 1.35,
                  ),
                ),
              ),
              Gap(6.h),
              Text(
                DateFormat('d MMM yyyy').format(
                    DateTime.fromMillisecondsSinceEpoch(note.updatedAt)),
                style: interRegular.copyWith(
                  fontSize: 10.sp,
                  color: AppColors.secondaryTextColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
