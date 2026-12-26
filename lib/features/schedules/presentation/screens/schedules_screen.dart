import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/soft_card.dart';
import '../../../substitution_engine/presentation/providers/engine_providers.dart';
import '../../domain/entities/department.dart';
import '../../domain/entities/teacher.dart';
import '../providers/schedule_providers.dart';

/// Tab 3: All 14 School Departments & 97 Teachers Official Timetables.
class SchedulesScreen extends ConsumerWidget {
  const SchedulesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final dataset = ref.watch(schoolDatasetProvider);
    final viewState = ref.watch(schedulesViewProvider);
    final notifier = ref.read(schedulesViewProvider.notifier);

    final activeDept =
        dataset.departmentById[viewState.departmentId] ??
        dataset.departments.first;
    final deptTeachers = dataset.teachersIn(activeDept.id);
    final query = viewState.searchQuery.trim();
    final filteredTeachers = query.isEmpty
        ? deptTeachers
        : deptTeachers
              .where(
                (t) =>
                    t.name.contains(query) ||
                    t.specialty.contains(query) ||
                    t.assignedSections.any((s) => s.contains(query)),
              )
              .toList(growable: false);

    return CustomScrollView(
      slivers: <Widget>[
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
          sliver: SliverToBoxAdapter(
            child: SoftCard(
              borderColor: p.tealBorder,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    '🗓️ جداول المدرسة والأقسام (البيانات الرسمية)',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: p.titleText,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'جميع معلمات المدرسة (${dataset.teachers.length} معلمة في ${dataset.departments.length} قسماً) • الجداول الرسمية بتاريخ ${AppConstants.officialScheduleDate}',
                    style: TextStyle(fontSize: 11.5, color: p.mutedText),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    key: ValueKey<String>(activeDept.id),
                    initialValue: activeDept.id,
                    isExpanded: true,
                    dropdownColor: p.cardBg,
                    decoration: InputDecoration(
                      labelText: 'اختاري القسم الدراسي',
                      prefixIcon: Icon(Icons.school_rounded, color: p.tealText),
                    ),
                    items: <DropdownMenuItem<String>>[
                      for (final d in dataset.departments)
                        DropdownMenuItem<String>(
                          value: d.id,
                          child: Text(
                            '${d.displayLabel} (${dataset.teachersIn(d.id).length})',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                    onChanged: (v) {
                      if (v != null) notifier.selectDepartment(v);
                    },
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 36,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: <Widget>[
                        for (var i = 0; i < AppConstants.schoolDays.length; i++)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 6),
                            child: ChoiceChip(
                              label: Text(AppConstants.schoolDays[i]),
                              selected:
                                  !viewState.showFullWeek &&
                                  viewState.selectedDayIndex == i,
                              onSelected: (_) => notifier.selectDay(i),
                              selectedColor: AppColors.teal700,
                              backgroundColor: p.tealSoftBg,
                              labelStyle: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color:
                                    (!viewState.showFullWeek &&
                                        viewState.selectedDayIndex == i)
                                    ? Colors.white
                                    : p.titleText,
                              ),
                            ),
                          ),
                        ChoiceChip(
                          label: const Text('الأسبوع كامل (للقسم)'),
                          selected: viewState.showFullWeek,
                          onSelected: (_) => notifier.setFullWeek(true),
                          selectedColor: AppColors.gold500,
                          backgroundColor: p.goldSoftBg,
                          labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: viewState.showFullWeek
                                ? Colors.white
                                : p.goldText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    onChanged: notifier.setSearchQuery,
                    decoration: InputDecoration(
                      hintText: 'بحث باسم المعلمة أو الصف (مثل 1/12ع)...',
                      prefixIcon: Icon(Icons.search_rounded, color: p.tealText),
                      isDense: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (filteredTeachers.isEmpty)
          SliverPadding(
            padding: const EdgeInsets.all(24),
            sliver: SliverToBoxAdapter(
              child: Center(
                child: Text(
                  'لا توجد نتائج مطابقة للبحث في هذا القسم.',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: p.mutedText,
                  ),
                ),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
            sliver: SliverList.separated(
              itemCount: filteredTeachers.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final teacher = filteredTeachers[index];
                return _TeacherScheduleCard(
                  teacher: teacher,
                  department: activeDept,
                  showFullWeek: viewState.showFullWeek,
                  selectedDayIndex: viewState.selectedDayIndex,
                  onTapChemPhysClass: teacher.isChemPhys
                      ? (dayIndex, period) {
                          ref
                              .read(engineSelectionProvider.notifier)
                              .jumpToSlot(
                                teacherId: teacher.id,
                                dayIndex: dayIndex,
                                period: period,
                              );
                          ref.read(activeTabIndexProvider.notifier).state = 1;
                        }
                      : null,
                );
              },
            ),
          ),
      ],
    );
  }
}

class _TeacherScheduleCard extends StatelessWidget {
  const _TeacherScheduleCard({
    required this.teacher,
    required this.department,
    required this.showFullWeek,
    required this.selectedDayIndex,
    this.onTapChemPhysClass,
  });

  final Teacher teacher;
  final Department department;
  final bool showFullWeek;
  final int selectedDayIndex;
  final void Function(int dayIndex, int period)? onTapChemPhysClass;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final accent = AppColors.parseHex(
      department.accentColorHex,
      fallback: AppColors.teal600,
    );
    final bg = p.isDark
        ? accent.withValues(alpha: 0.2)
        : AppColors.parseHex(department.bgColorHex, fallback: AppColors.teal50);
    final border = p.isDark
        ? accent.withValues(alpha: 0.45)
        : AppColors.parseHex(
            department.borderColorHex,
            fallback: AppColors.teal200,
          );

    return SoftCard(
      padding: const EdgeInsets.all(13),
      topAccentColor: accent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: border),
                ),
                child: Text(
                  teacher.isChemPhys ? teacher.specialtyIcon : department.icon,
                  style: const TextStyle(fontSize: 17),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '${teacher.formalName} (${teacher.specialty})',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: p.strongText,
                      ),
                    ),
                    Text(
                      teacher.phone != null
                          ? '📞 ${teacher.phone} • ${teacher.weeklyLoad} حصة أسبوعياً'
                          : '${teacher.weeklyLoad} حصة أسبوعياً',
                      style: TextStyle(
                        fontSize: 11,
                        color: p.mutedText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              if (teacher.isChemPhys)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: p.tealSoftBg,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: p.tealBorder),
                  ),
                  child: Text(
                    'انقري للحصة',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: p.tealText,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (!showFullWeek)
            _SingleDayStrip(
              teacher: teacher,
              dayIndex: selectedDayIndex,
              accent: accent,
              onTapClass: onTapChemPhysClass,
            )
          else
            _FullWeekMiniTable(
              teacher: teacher,
              onTapClass: onTapChemPhysClass,
            ),
        ],
      ),
    );
  }
}

class _SingleDayStrip extends StatelessWidget {
  const _SingleDayStrip({
    required this.teacher,
    required this.dayIndex,
    required this.accent,
    this.onTapClass,
  });

  final Teacher teacher;
  final int dayIndex;
  final Color accent;
  final void Function(int dayIndex, int period)? onTapClass;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        for (var p = 1; p <= 7; p++) ...<Widget>[
          Expanded(child: _buildDayCell(context, p)),
          if (p < 7) const SizedBox(width: 4),
        ],
      ],
    );
  }

  Widget _buildDayCell(BuildContext context, int period) {
    final pal = context.palette;
    final cell = teacher.slotAt(dayIndex, period);
    final isMeeting = teacher.hasMeetingAt(dayIndex, period);
    final isExcluded = teacher.isChemPhys && period == 7;
    final hasClass = teacher.hasClassAt(dayIndex, period);

    Color bg = pal.emeraldSoftBg;
    Color fg = pal.emeraldText;
    Color borderColor = pal.emeraldBorder.withValues(alpha: 0.4);
    var display = '—';

    if (isExcluded) {
      bg = pal.roseSoftBg;
      fg = pal.roseText;
      borderColor = pal.roseBorder;
      display = '🚫';
    } else if (isMeeting) {
      bg = pal.amberSoftBg;
      fg = pal.amberText;
      borderColor = pal.amberBorder;
      display = 'اجتماع';
    } else if (hasClass) {
      bg = pal.isDark
          ? accent.withValues(alpha: 0.24)
          : accent.withValues(alpha: 0.12);
      fg = pal.isDark ? pal.strongText : accent;
      borderColor = accent.withValues(alpha: pal.isDark ? 0.55 : 0.35);
      display = cell;
    }

    final widget = Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: <Widget>[
          Text(
            'ح$period',
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              color: pal.mutedText,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              display,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );

    if (hasClass && !isExcluded && onTapClass != null) {
      return InkWell(
        onTap: () => onTapClass!(dayIndex, period),
        borderRadius: BorderRadius.circular(8),
        child: widget,
      );
    }
    return widget;
  }
}

class _FullWeekMiniTable extends StatelessWidget {
  const _FullWeekMiniTable({required this.teacher, this.onTapClass});

  final Teacher teacher;
  final void Function(int dayIndex, int period)? onTapClass;

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Table(
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        columnWidths: const <int, TableColumnWidth>{
          0: FixedColumnWidth(62),
          1: FixedColumnWidth(54),
          2: FixedColumnWidth(54),
          3: FixedColumnWidth(54),
          4: FixedColumnWidth(54),
          5: FixedColumnWidth(54),
          6: FixedColumnWidth(54),
          7: FixedColumnWidth(54),
        },
        border: TableBorder.all(
          color: pal.subtleBorder,
          borderRadius: BorderRadius.circular(8),
        ),
        children: <TableRow>[
          TableRow(
            decoration: const BoxDecoration(color: AppColors.teal700),
            children: <Widget>[
              const Padding(
                padding: EdgeInsets.all(5),
                child: Text(
                  'اليوم',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              for (var p = 1; p <= 7; p++)
                Padding(
                  padding: const EdgeInsets.all(5),
                  child: Text(
                    'ح$p',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
            ],
          ),
          for (var d = 0; d < AppConstants.schoolDays.length; d++)
            TableRow(
              children: <Widget>[
                Container(
                  color: pal.tealSoftBg,
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  alignment: Alignment.center,
                  child: Text(
                    AppConstants.schoolDays[d],
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: pal.titleText,
                    ),
                  ),
                ),
                for (var p = 1; p <= 7; p++) _weekCell(context, d, p),
              ],
            ),
        ],
      ),
    );
  }

  Widget _weekCell(BuildContext context, int d, int p) {
    final pal = context.palette;
    final val = teacher.slotAt(d, p);
    final isMeeting = teacher.hasMeetingAt(d, p);
    final isExcluded = teacher.isChemPhys && p == 7;
    final hasClass = teacher.hasClassAt(d, p);

    final child = Container(
      color: isExcluded
          ? pal.roseSoftBg
          : isMeeting
          ? pal.amberSoftBg
          : hasClass
          ? pal.tealSoftBg
          : pal.cardBg,
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
      alignment: Alignment.center,
      child: Text(
        isExcluded
            ? '🚫'
            : val.isEmpty
            ? '—'
            : val,
        style: TextStyle(
          fontSize: isMeeting ? 9.5 : 10.5,
          fontWeight: hasClass || isMeeting ? FontWeight.w800 : FontWeight.w500,
          color: isMeeting
              ? pal.amberText
              : hasClass
              ? pal.tealText
              : pal.mutedText,
        ),
      ),
    );

    if (hasClass && !isExcluded && onTapClass != null) {
      return InkWell(onTap: () => onTapClass!(d, p), child: child);
    }
    return child;
  }
}
