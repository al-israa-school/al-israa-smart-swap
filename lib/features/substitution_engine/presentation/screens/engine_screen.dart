import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/arabic_date_formatter.dart';
import '../../../../core/utils/external_launcher.dart';
import '../../../../core/widgets/soft_card.dart';
import '../../../schedules/domain/entities/teacher.dart';
import '../../../schedules/presentation/providers/schedule_providers.dart';
import '../../domain/entities/engine_models.dart';
import '../../domain/entities/substitution_record.dart';
import '../providers/engine_providers.dart';
import '../widgets/candidate_card.dart';
import '../widgets/confirm_substitution_sheet.dart';

/// Tab 2: High-performance Smart Substitution & Reserve Engine screen.
class EngineScreen extends ConsumerStatefulWidget {
  const EngineScreen({super.key});

  @override
  ConsumerState<EngineScreen> createState() => _EngineScreenState();
}

class _EngineScreenState extends ConsumerState<EngineScreen> {
  String _candidateSearch = '';

  Future<void> _pickDate(DateTime current) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2025),
      lastDate: DateTime(2030),
      locale: const Locale('ar'),
    );
    if (picked != null) {
      ref.read(engineSelectionProvider.notifier).setDate(picked);
    }
  }

  Future<void> _handleConfirmCandidate(
    EngineEvaluation evaluation,
    EngineSelectionState selection,
    SubstituteCandidate candidate,
  ) async {
    final p = context.palette;
    final record = await showModalBottomSheet<SubstitutionRecord>(
      context: context,
      isScrollControlled: true,
      backgroundColor: p.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => ConfirmSubstitutionSheet(
        originalTeacher: evaluation.originalTeacher,
        candidate: candidate,
        dayIndex: selection.dayIndex,
        date: selection.date,
        period: selection.period,
        targetSection: evaluation.targetSection,
        initialReason: selection.reason,
      ),
    );

    if (record == null || !mounted) return;
    await ref.read(recordsProvider.notifier).addRecord(record);
    ref.read(selectedPrintRecordProvider.notifier).state = record;
    ref.read(activeTabIndexProvider.notifier).state = 5;

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'تم اعتماد ${record.substituteTeacherName} وإصدار النموذج الرسمي المزدوج',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final dataset = ref.watch(schoolDatasetProvider);
    final selection = ref.watch(engineSelectionProvider);
    final evaluation = ref.watch(engineEvaluationProvider);
    final notifier = ref.read(engineSelectionProvider.notifier);

    final visibleGroups = evaluation.groupsForFilter(selection.selectedTier);
    final query = _candidateSearch.trim();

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
                    '⚡ محرّك التبديل الذكي وتوزيع الاحتياط',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: p.titleText,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'حددي اليوم والمعلمة والحصة، وسيعرض المحرّك فوراً أفضل المرشحات مع اقتراح حصص التعويض المتبادلة',
                    style: TextStyle(fontSize: 12, color: p.mutedText),
                  ),
                  const SizedBox(height: 12),
                  _ModeSegmentedBar(
                    selected: selection.mode,
                    onChanged: notifier.setMode,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _LabeledField(
                          label: 'اليوم',
                          child: DropdownButtonFormField<int>(
                            key: ValueKey<int>(selection.dayIndex),
                            initialValue: selection.dayIndex,
                            isExpanded: true,
                            dropdownColor: p.cardBg,
                            items: <DropdownMenuItem<int>>[
                              for (var i = 0; i < AppConstants.schoolDays.length; i++)
                                DropdownMenuItem<int>(
                                  value: i,
                                  child: Text(
                                    AppConstants.schoolDays[i],
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                            ],
                            onChanged: (v) {
                              if (v != null) notifier.setDay(v);
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _LabeledField(
                          label: 'التاريخ',
                          child: InkWell(
                            onTap: () => _pickDate(selection.date),
                            borderRadius: BorderRadius.circular(12),
                            child: InputDecorator(
                              decoration: InputDecoration(
                                suffixIcon: Icon(
                                  Icons.calendar_today_rounded,
                                  size: 16,
                                  color: p.tealText,
                                ),
                              ),
                              child: Text(
                                ArabicDateFormatter.toDisplayDate(
                                  selection.date,
                                ),
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: p.strongText,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _LabeledField(
                    label: 'المعلمة (قسم الكيمياء والفيزياء)',
                    child: DropdownButtonFormField<String>(
                      key: ValueKey<String>(selection.teacherId),
                      initialValue: selection.teacherId,
                      isExpanded: true,
                      dropdownColor: p.cardBg,
                      items: <DropdownMenuItem<String>>[
                        for (final t in dataset.chemPhysTeachers)
                          DropdownMenuItem<String>(
                            value: t.id,
                            child: Text(
                              '${t.specialtyIcon} ${t.name} (${t.isDepartmentHead ? '${t.specialty} - رئيسة القسم' : t.specialty})',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                      onChanged: (v) {
                        if (v != null) notifier.setTeacher(v);
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  _LabeledField(
                    label: 'سبب التبديل / الاحتياط',
                    child: DropdownButtonFormField<String>(
                      key: ValueKey<String>(selection.reason),
                      initialValue: selection.reason,
                      isExpanded: true,
                      dropdownColor: p.cardBg,
                      items: <DropdownMenuItem<String>>[
                        for (final r in AppConstants.substitutionReasons)
                          DropdownMenuItem<String>(
                            value: r,
                            child: Text(
                              r,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                      onChanged: (v) {
                        if (v != null) notifier.setReason(v);
                      },
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'اختاري الحصة المراد تغطيتها:',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: p.mutedText,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: p.roseSoftBg,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: p.roseBorder),
                        ),
                        child: Text(
                          'الحصة 7 مستبعدة تلقائياً 🚫',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: p.roseText,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _PeriodPickerGrid(
                    teacher: evaluation.originalTeacher,
                    dayIndex: selection.dayIndex,
                    selectedPeriod: selection.period,
                    onPickPeriod: notifier.setPeriod,
                  ),
                  const SizedBox(height: 12),
                  _SelectedSlotSummaryBanner(
                    evaluation: evaluation,
                    selection: selection,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (evaluation.canSubstitute) ...<Widget>[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  SizedBox(
                    height: 38,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: <Widget>[
                        _TierChip(
                          label: 'كل الأولويات (${evaluation.totalCandidates})',
                          selected: selection.selectedTier == null,
                          activeColor: AppColors.teal700,
                          borderColor: p.tealBorder,
                          textColor: p.tealText,
                          onTap: () => notifier.setTierFilter(null),
                        ),
                        const SizedBox(width: 6),
                        for (final g in evaluation.groups) ...<Widget>[
                          _TierChip(
                            label: '${g.filterChipLabel} (${g.candidates.length})',
                            selected: selection.selectedTier == g.tier,
                            activeColor: _tierAccent(g.tier),
                            borderColor: _tierBorder(p, g.tier),
                            textColor: _tierTextColor(p, g.tier),
                            onTap: () => notifier.setTierFilter(g.tier),
                          ),
                          const SizedBox(width: 6),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    onChanged: (val) => setState(() => _candidateSearch = val),
                    decoration: InputDecoration(
                      hintText: 'بحث سريع باسم المعلمة أو القسم...',
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: p.tealText,
                      ),
                      isDense: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
          for (final group in visibleGroups)
            ..._buildTierSlivers(
              p: p,
              group: group,
              query: query,
              evaluation: evaluation,
              selection: selection,
            ),
        ] else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            sliver: SliverToBoxAdapter(
              child: SoftCard(
                backgroundColor: p.amberSoftBg,
                borderColor: p.amberBorder,
                child: Column(
                  children: <Widget>[
                    const Text('ℹ️', style: TextStyle(fontSize: 28)),
                    const SizedBox(height: 6),
                    Text(
                      evaluation.isExcludedPeriod
                          ? 'الحصة السابعة مستبعدة تلقائياً لقسم الكيمياء والفيزياء.'
                          : '${evaluation.originalTeacher.formalName} متفرغة في هذا اليوم / الحصة. اختاري حصة بها فصل أعلاه أو غيّري اليوم.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: p.amberText,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        const SliverPadding(padding: EdgeInsets.only(bottom: 28)),
      ],
    );
  }

  List<Widget> _buildTierSlivers({
    required AppPalette p,
    required TierGroup group,
    required String query,
    required EngineEvaluation evaluation,
    required EngineSelectionState selection,
  }) {
    final filtered = query.isEmpty
        ? group.candidates
        : group.candidates
              .where(
                (c) =>
                    c.teacher.name.contains(query) ||
                    c.department.name.contains(query) ||
                    c.teacher.specialty.contains(query),
              )
              .toList(growable: false);

    if (query.isNotEmpty && filtered.isEmpty) {
      return const <Widget>[];
    }

    return <Widget>[
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
        sliver: SliverToBoxAdapter(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: _tierBg(p, group.tier),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _tierBorder(p, group.tier), width: 1.5),
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    group.title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: p.strongText,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: p.cardBg,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: p.subtleBorder),
                  ),
                  child: Text(
                    '${filtered.length} متفرغة',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: p.bodyText,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      if (filtered.isEmpty)
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          sliver: SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: p.cardBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.subtleBorder),
              ),
              child: Text(
                'لا توجد معلمات متفرغات مطابقة لوضع التصفية الحالي ضمن هذه الأولوية.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: p.mutedText),
              ),
            ),
          ),
        )
      else
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          sliver: SliverList.separated(
            itemCount: filtered.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final cand = filtered[index];
              return CandidateCard(
                candidate: cand,
                originalTeacher: evaluation.originalTeacher,
                dayIndex: selection.dayIndex,
                date: selection.date,
                period: selection.period,
                targetSection: evaluation.targetSection,
                onConfirm: () =>
                    _handleConfirmCandidate(evaluation, selection, cand),
              );
            },
          ),
        ),
    ];
  }

  Color _tierAccent(PriorityTier tier) {
    switch (tier) {
      case PriorityTier.tier1:
        return AppColors.sky600;
      case PriorityTier.tier2:
        return AppColors.teal600;
      case PriorityTier.tier3:
        return AppColors.emerald600;
      case PriorityTier.tier4:
        return AppColors.slate600;
    }
  }

  Color _tierBg(AppPalette p, PriorityTier tier) {
    switch (tier) {
      case PriorityTier.tier1:
        return p.skySoftBg;
      case PriorityTier.tier2:
        return p.tealSoftBg;
      case PriorityTier.tier3:
        return p.emeraldSoftBg;
      case PriorityTier.tier4:
        return p.cardBgAlt;
    }
  }

  Color _tierBorder(AppPalette p, PriorityTier tier) {
    switch (tier) {
      case PriorityTier.tier1:
        return p.skyBorder;
      case PriorityTier.tier2:
        return p.tealBorder;
      case PriorityTier.tier3:
        return p.emeraldBorder;
      case PriorityTier.tier4:
        return p.subtleBorder;
    }
  }

  Color _tierTextColor(AppPalette p, PriorityTier tier) {
    switch (tier) {
      case PriorityTier.tier1:
        return p.skyText;
      case PriorityTier.tier2:
        return p.tealText;
      case PriorityTier.tier3:
        return p.emeraldText;
      case PriorityTier.tier4:
        return p.bodyText;
    }
  }
}

class _ModeSegmentedBar extends StatelessWidget {
  const _ModeSegmentedBar({required this.selected, required this.onChanged});

  final EngineMode selected;
  final ValueChanged<EngineMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: p.tealSoftBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.tealBorder),
      ),
      child: Row(
        children: <Widget>[
          for (final mode in EngineMode.values)
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(mode),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected == mode
                        ? AppColors.teal600
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    mode.arabicLabel,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: selected == mode ? Colors.white : p.tealText,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _LabeledField extends StatelessWidget {
  const _LabeledField({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            color: context.palette.mutedText,
          ),
        ),
        const SizedBox(height: 4),
        child,
      ],
    );
  }
}

class _PeriodPickerGrid extends StatelessWidget {
  const _PeriodPickerGrid({
    required this.teacher,
    required this.dayIndex,
    required this.selectedPeriod,
    required this.onPickPeriod,
  });

  final Teacher teacher;
  final int dayIndex;
  final int selectedPeriod;
  final ValueChanged<int> onPickPeriod;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: AppConstants.periodSlots.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 1.05,
      ),
      itemBuilder: (context, index) {
        final slot = AppConstants.periodSlots[index];
        if (slot.isExcludedForChemPhys) {
          return Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: p.roseSoftBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: p.roseBorder, width: 1.4),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  '🚫 الحصة 7',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: p.roseText,
                  ),
                ),
                Text(
                  slot.startTime,
                  style: TextStyle(fontSize: 9.5, color: p.mutedText),
                ),
                Text(
                  'مستبعدة',
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    color: p.roseText,
                  ),
                ),
              ],
            ),
          );
        }

        final section = teacher.slotAt(dayIndex, slot.number);
        final hasClass = teacher.hasClassAt(dayIndex, slot.number);
        final isSelected = hasClass && slot.number == selectedPeriod;

        if (!hasClass) {
          return Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: p.cardBgAlt,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: p.subtleBorder),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  slot.shortLabel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: p.mutedText,
                  ),
                ),
                Text(
                  slot.startTime,
                  style: TextStyle(
                    fontSize: 9.5,
                    color: p.mutedText.withValues(alpha: 0.8),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'فراغ',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: p.emeraldText,
                  ),
                ),
              ],
            ),
          );
        }

        return InkWell(
          onTap: () => onPickPeriod(slot.number),
          borderRadius: BorderRadius.circular(12),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.teal700 : p.cardBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? AppColors.gold500 : p.tealBorder,
                width: 2,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  slot.shortLabel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: isSelected ? Colors.white : p.titleText,
                  ),
                ),
                Text(
                  slot.startTime,
                  style: TextStyle(
                    fontSize: 9.5,
                    color: isSelected ? AppColors.teal100 : p.mutedText,
                  ),
                ),
                const SizedBox(height: 3),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 1.5,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.gold500 : p.tealPillBg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    section,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: isSelected ? Colors.white : p.tealText,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SelectedSlotSummaryBanner extends StatelessWidget {
  const _SelectedSlotSummaryBanner({
    required this.evaluation,
    required this.selection,
  });

  final EngineEvaluation evaluation;
  final EngineSelectionState selection;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final teacher = evaluation.originalTeacher;
    final periodInfo = AppConstants.periodInfo(selection.period);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.tealSoftBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.tealBorder),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.teal700,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              teacher.specialtyIcon,
              style: const TextStyle(fontSize: 22),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  evaluation.canSubstitute
                      ? 'تغطية حصة ${teacher.formalName} — صف ${evaluation.targetSection} (${teacher.specialty})'
                      : '${teacher.formalName} — لا توجد حصة مختارة',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: p.titleText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${AppConstants.dayName(selection.dayIndex)} (${ArabicDateFormatter.toDisplayDate(selection.date)}) • ${periodInfo.shortLabel} (${periodInfo.timeRange}) • ${selection.reason}',
                  style: TextStyle(
                    fontSize: 11,
                    color: p.mutedText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          if (teacher.phone != null) ...<Widget>[
            const SizedBox(width: 6),
            IconButton(
              onPressed: () => ExternalLauncher.callPhone(
                context: context,
                phone: teacher.phone!,
              ),
              tooltip: 'اتصال مباشر',
              style: IconButton.styleFrom(
                backgroundColor: p.cardBg,
                side: BorderSide(color: p.tealBorder),
              ),
              icon: Icon(
                Icons.phone_rounded,
                size: 18,
                color: p.tealText,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TierChip extends StatelessWidget {
  const _TierChip({
    required this.label,
    required this.selected,
    required this.activeColor,
    required this.borderColor,
    required this.textColor,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color activeColor;
  final Color borderColor;
  final Color textColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? activeColor : p.chipInactiveBg,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: selected ? activeColor : borderColor),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            color: selected ? Colors.white : textColor,
          ),
        ),
      ),
    );
  }
}
