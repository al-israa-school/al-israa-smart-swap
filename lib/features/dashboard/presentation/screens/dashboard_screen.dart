import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/horizontal_bar_chart.dart';
import '../../../../core/widgets/soft_card.dart';
import '../../../schedules/domain/entities/school_dataset.dart';
import '../../../schedules/domain/entities/teacher.dart';
import '../../../schedules/presentation/providers/schedule_providers.dart';
import '../../../substitution_engine/presentation/providers/engine_providers.dart';

/// Tab 1: Overview Dashboard with KPIs, weekly load chart, smart priority ladder,
/// and interactive today's department schedule grid.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dataset = ref.watch(schoolDatasetProvider);
    final totalRecords = ref.watch(recordsProvider.select((list) => list.length));
    final pendingCount = ref.watch(pendingCompensationsCountProvider);
    final selectedDay = ref.watch(dashboardDayIndexProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: <Widget>[
        _HeroCard(
          onStartEngine: () => ref.read(activeTabIndexProvider.notifier).state = 1,
          onDemoScenario: () {
            ref.read(engineSelectionProvider.notifier).loadDemoScenario();
            ref.read(activeTabIndexProvider.notifier).state = 1;
          },
        ),
        const SizedBox(height: 14),
        _KpiGrid(
          dataset: dataset,
          totalRecords: totalRecords,
          pendingCount: pendingCount,
          onTapRecords: () => ref.read(activeTabIndexProvider.notifier).state = 4,
          onTapDirectory: () =>
              ref.read(activeTabIndexProvider.notifier).state = 3,
          onTapSchedules: () =>
              ref.read(activeTabIndexProvider.notifier).state = 2,
        ),
        const SizedBox(height: 14),
        _WeeklyLoadChartCard(teachers: dataset.chemPhysTeachers),
        const SizedBox(height: 14),
        const _PriorityLadderCard(),
        const SizedBox(height: 14),
        _QuickTodayGridCard(
          teachers: dataset.chemPhysTeachers,
          selectedDay: selectedDay,
          onDayChanged: (day) =>
              ref.read(dashboardDayIndexProvider.notifier).state = day,
          onJumpToSlot: (teacherId, dayIndex, period) {
            ref
                .read(engineSelectionProvider.notifier)
                .jumpToSlot(
                  teacherId: teacherId,
                  dayIndex: dayIndex,
                  period: period,
                );
            ref.read(activeTabIndexProvider.notifier).state = 1;
          },
        ),
        const SizedBox(height: 16),
        const _LeadershipFooter(),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.onStartEngine,
    required this.onDemoScenario,
  });

  final VoidCallback onStartEngine;
  final VoidCallback onDemoScenario;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SoftCard(
      borderColor: p.tealBorder,
      gradient: p.heroGradient,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'توزيع ذكي، عادل، وموثّق خلال ثوانٍ',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: p.titleText,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'منصة تفاعلية لقسم الكيمياء والفيزياء مبنية على الجداول الرسمية الفعلية لثانوية الإسراء للبنات (${AppConstants.officialScheduleDate})، تدير التبديل والاحتياط وفق سلم أولويات صارم مع استبعاد الحصة السابعة تلقائياً وإصدار نسختين رسميتين للطباعة.',
            style: TextStyle(
              fontSize: 13,
              height: 1.55,
              color: p.bodyText,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: FilledButton.icon(
                  onPressed: onStartEngine,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.teal600,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.bolt_rounded, size: 19),
                  label: const Text(
                    'بدء تبديل أو احتياط',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: onDemoScenario,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.gold500,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.play_circle_outline_rounded, size: 19),
                  label: const Text(
                    'تجربة سيناريو حي',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _KpiGrid extends StatelessWidget {
  const _KpiGrid({
    required this.dataset,
    required this.totalRecords,
    required this.pendingCount,
    required this.onTapRecords,
    required this.onTapDirectory,
    required this.onTapSchedules,
  });

  final SchoolDataset dataset;
  final int totalRecords;
  final int pendingCount;
  final VoidCallback onTapRecords;
  final VoidCallback onTapDirectory;
  final VoidCallback onTapSchedules;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 1.52,
      children: <Widget>[
        _KpiTile(
          icon: '👩‍🏫',
          iconBg: p.tealPillBg,
          valueColor: p.tealText,
          subtitleColor: p.tealText,
          label: 'معلمات الكيمياء والفيزياء',
          value: '${dataset.chemPhysTeachers.length}',
          subtitle:
              '${dataset.physicsCount} فيزياء • ${dataset.chemistryCount} كيمياء',
          onTap: onTapDirectory,
        ),
        _KpiTile(
          icon: '⚛️',
          iconBg: p.skyPillBg,
          valueColor: p.skyText,
          subtitleColor: p.skyText,
          label: 'إجمالي الحصص الأسبوعية',
          value: '${dataset.chemPhysWeeklyLoad}',
          subtitle:
              '${dataset.physicsWeeklyLoad} فيزياء • ${dataset.chemistryWeeklyLoad} كيمياء',
        ),
        _KpiTile(
          icon: '🏫',
          iconBg: p.emeraldPillBg,
          valueColor: p.emeraldText,
          subtitleColor: p.emeraldText,
          label: 'معلمات المدرسة المشمولات',
          value: '${dataset.teachers.length}',
          subtitle: 'في ${dataset.departments.length} قسماً وتخصصاً',
          onTap: onTapSchedules,
        ),
        _KpiTile(
          icon: '🔄',
          iconBg: p.amberSoftBg,
          valueColor: p.amberText,
          subtitleColor: p.amberText,
          label: 'سجلات التبديل / التعويض',
          value: '$totalRecords',
          subtitle: '$pendingCount تعويضات معلقة',
          onTap: onTapRecords,
        ),
      ],
    );
  }
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({
    required this.icon,
    required this.iconBg,
    required this.valueColor,
    required this.subtitleColor,
    required this.label,
    required this.value,
    required this.subtitle,
    this.onTap,
  });

  final String icon;
  final Color iconBg;
  final Color valueColor;
  final Color subtitleColor;
  final String label;
  final String value;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: SoftCard(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: <Widget>[
            Container(
              width: 42,
              height: 42,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(icon, style: const TextStyle(fontSize: 20)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      color: p.mutedText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: valueColor,
                      height: 1.15,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      color: subtitleColor,
                      fontWeight: FontWeight.w700,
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

class _WeeklyLoadChartCard extends StatelessWidget {
  const _WeeklyLoadChartCard({required this.teachers});

  final List<Teacher> teachers;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final physicsColor = p.isDark ? const Color(0xFF38BDF8) : AppColors.sky600;
    final chemColor = p.isDark ? const Color(0xFF2DD4BF) : AppColors.teal600;
    final maxLoad = teachers.fold<int>(
      1,
      (max, t) => t.weeklyLoad > max ? t.weeklyLoad : max,
    );
    final data = teachers
        .map(
          (t) => BarChartDatum(
            label: t.name,
            value: t.weeklyLoad,
            color: t.isPhysics ? physicsColor : chemColor,
            trailingText: '${t.weeklyLoad} حصة',
          ),
        )
        .toList(growable: false);

    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'توزيع الأنصبة الأسبوعية لقسم الكيمياء والفيزياء',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: p.titleText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'جميع الحصص موزعة على الفترات (1 إلى 6) فقط — صفر حصص سابعة',
                      style: TextStyle(fontSize: 11.5, color: p.mutedText),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  _LegendItem(color: physicsColor, label: 'فيزياء'),
                  const SizedBox(height: 3),
                  _LegendItem(color: chemColor, label: 'كيمياء'),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          HorizontalBarChart(items: data, maxValue: maxLoad),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: context.palette.bodyText,
          ),
        ),
      ],
    );
  }
}

class _PriorityLadderCard extends StatelessWidget {
  const _PriorityLadderCard();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'سلم الأولويات الذكي للتغطية',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: p.titleText,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'يرتب المحرّك المعلمات المتفرغات تلقائياً من الأقرب تخصصاً للأوسع',
            style: TextStyle(fontSize: 11.5, color: p.mutedText),
          ),
          const SizedBox(height: 12),
          _PriorityRow(
            rank: '1',
            title: 'معلمات الفيزياء ⚛️ (تبديل / احتياط داخلي)',
            description:
                'أولوية قصوى لنفس التخصص لتوحيد المنهج واستمرارية التدريس',
            bgColor: p.skySoftBg,
            borderColor: p.skyBorder,
            badgeColor: AppColors.sky600,
            textColor: p.skyText,
          ),
          const SizedBox(height: 8),
          _PriorityRow(
            rank: '2',
            title: 'معلمات الكيمياء 🧪 (داخلي ضمن القسم)',
            description:
                'تغطية داخلية ضمن القسم؛ إذا كانت لنفس الصف والتخصص تُحتسب احتياطاً داخلياً',
            bgColor: p.tealSoftBg,
            borderColor: p.tealBorder,
            badgeColor: AppColors.teal600,
            textColor: p.tealText,
          ),
          const SizedBox(height: 8),
          _PriorityRow(
            rank: '3',
            title: 'قسم الأحياء والجيولوجيا 🧬 (تبديل خارجي)',
            description:
                'تعاون بين القسمين العلميين مع اقتراح وتتبع تعويض الحصة تلقائياً',
            bgColor: p.emeraldSoftBg,
            borderColor: p.emeraldBorder,
            badgeColor: AppColors.emerald600,
            textColor: p.emeraldText,
          ),
          const SizedBox(height: 8),
          _PriorityRow(
            rank: '4',
            title: 'بقية أقسام المدرسة 🏫 (تضمين كامل)',
            description:
                'جميع معلمات المدرسة المتفرغات مع استبعاد أوقات اجتماعات الأقسام',
            bgColor: p.cardBgAlt,
            borderColor: p.subtleBorder,
            badgeColor: AppColors.slate600,
            textColor: p.bodyText,
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: p.roseSoftBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: p.roseBorder),
            ),
            child: Row(
              children: <Widget>[
                const Text('🚫', style: TextStyle(fontSize: 15)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'قاعدة الحصة السابعة: مستبعدة تلقائياً لأن قسم الكيمياء والفيزياء لا يأخذ حصصاً سابعة.',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: p.roseText,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PriorityRow extends StatelessWidget {
  const _PriorityRow({
    required this.rank,
    required this.title,
    required this.description,
    required this.bgColor,
    required this.borderColor,
    required this.badgeColor,
    required this.textColor,
  });

  final String rank;
  final String title;
  final String description;
  final Color bgColor;
  final Color borderColor;
  final Color badgeColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: badgeColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              rank,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: textColor.withValues(alpha: 0.88),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickTodayGridCard extends StatelessWidget {
  const _QuickTodayGridCard({
    required this.teachers,
    required this.selectedDay,
    required this.onDayChanged,
    required this.onJumpToSlot,
  });

  final List<Teacher> teachers;
  final int selectedDay;
  final ValueChanged<int> onDayChanged;
  final void Function(String teacherId, int dayIndex, int period) onJumpToSlot;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SoftCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'نظرة سريعة على حصص اليوم في القسم',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: p.titleText,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'انقري على أي حصة لنقلها فوراً إلى محرّك التبديل والاحتياط',
            style: TextStyle(fontSize: 11.5, color: p.mutedText),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: AppConstants.schoolDays.length,
              separatorBuilder: (_, _) => const SizedBox(width: 6),
              itemBuilder: (context, index) {
                final active = index == selectedDay;
                return ChoiceChip(
                  label: Text(AppConstants.schoolDays[index]),
                  selected: active,
                  onSelected: (_) => onDayChanged(index),
                  selectedColor: AppColors.teal700,
                  backgroundColor: p.tealSoftBg,
                  side: BorderSide(
                    color: active ? AppColors.teal700 : p.tealBorder,
                  ),
                  labelStyle: TextStyle(
                    color: active ? Colors.white : p.titleText,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Table(
              defaultVerticalAlignment: TableCellVerticalAlignment.middle,
              columnWidths: const <int, TableColumnWidth>{
                0: FixedColumnWidth(136),
                1: FixedColumnWidth(68),
                2: FixedColumnWidth(68),
                3: FixedColumnWidth(68),
                4: FixedColumnWidth(68),
                5: FixedColumnWidth(68),
                6: FixedColumnWidth(68),
                7: FixedColumnWidth(60),
              },
              border: TableBorder.all(
                color: p.subtleBorder,
                borderRadius: BorderRadius.circular(10),
              ),
              children: <TableRow>[
                TableRow(
                  decoration: const BoxDecoration(color: AppColors.teal700),
                  children: <Widget>[
                    const Padding(
                      padding: EdgeInsets.all(8),
                      child: Text(
                        'المعلمة',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    for (final slot in AppConstants.periodSlots)
                      Container(
                        color: slot.isExcludedForChemPhys
                            ? AppColors.slate700
                            : null,
                        padding: const EdgeInsets.symmetric(
                          vertical: 6,
                          horizontal: 4,
                        ),
                        child: Column(
                          children: <Widget>[
                            Text(
                              slot.ordinalLabel,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 11,
                              ),
                            ),
                            Text(
                              slot.isExcludedForChemPhys
                                  ? 'مستبعدة'
                                  : slot.startTime,
                              style: const TextStyle(
                                color: AppColors.teal100,
                                fontSize: 9.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                for (final teacher in teachers)
                  TableRow(
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 7,
                        ),
                        child: Row(
                          children: <Widget>[
                            Text(
                              teacher.specialtyIcon,
                              style: const TextStyle(fontSize: 13),
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                teacher.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: p.strongText,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      for (var period = 1; period <= 6; period++)
                        _buildCell(context, teacher, selectedDay, period),
                      Container(
                        color: p.cardBgAlt,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        alignment: Alignment.center,
                        child: const Text('🚫', style: TextStyle(fontSize: 12)),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCell(
    BuildContext context,
    Teacher teacher,
    int dayIndex,
    int period,
  ) {
    final p = context.palette;
    final section = teacher.slotAt(dayIndex, period);
    if (section.isEmpty) {
      return Container(
        color: p.emeraldSoftBg.withValues(alpha: p.isDark ? 0.55 : 0.6),
        padding: const EdgeInsets.symmetric(vertical: 9),
        alignment: Alignment.center,
        child: Text(
          'متفرغة',
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            color: p.emeraldText,
          ),
        ),
      );
    }

    final isPhysics = teacher.isPhysics;
    return Padding(
      padding: const EdgeInsets.all(3),
      child: InkWell(
        onTap: () => onJumpToSlot(teacher.id, dayIndex, period),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isPhysics ? p.skyPillBg : p.tealPillBg,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isPhysics ? p.skyBorder : p.tealBorder,
            ),
          ),
          child: Text(
            section,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: isPhysics ? p.skyText : p.tealText,
            ),
          ),
        ),
      ),
    );
  }
}

class _LeadershipFooter extends StatelessWidget {
  const _LeadershipFooter();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: <Widget>[
          Text(
            'رئيسة القسم: ${AppConstants.departmentHead}  |  مديرة المدرسة: ${AppConstants.principal}',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: p.tealText,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            'إعداد: ${AppConstants.preparedBy} (${AppConstants.departmentName}) • ${AppConstants.schoolName} • ${AppConstants.country} • الجداول الرسمية (${AppConstants.officialScheduleDate})',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 10.5, color: p.mutedText),
          ),
        ],
      ),
    );
  }
}
