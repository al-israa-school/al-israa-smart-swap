import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/external_launcher.dart';
import '../../../../core/utils/whatsapp_formatter.dart';
import '../../../../core/widgets/soft_card.dart';
import '../../../schedules/domain/entities/teacher.dart';
import '../../../schedules/presentation/providers/schedule_providers.dart';
import '../../../substitution_engine/presentation/providers/engine_providers.dart';

/// Tab 4: Chemistry & Physics Department Teacher Directory.
class DirectoryScreen extends ConsumerWidget {
  const DirectoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final dataset = ref.watch(schoolDatasetProvider);
    final filter = ref.watch(directoryFilterProvider);
    final allDept = dataset.chemPhysTeachers;
    final filtered = filter == 'all'
        ? allDept
        : allDept.where((t) => t.specialty == filter).toList(growable: false);

    return CustomScrollView(
      slivers: <Widget>[
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          sliver: SliverToBoxAdapter(
            child: SoftCard(
              borderColor: p.tealBorder,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    '📱 دليل معلمات قسم الكيمياء والفيزياء',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: p.titleText,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'تواصل فوري عبر واتساب أو الاتصال المباشر مع رسالة جاهزة لتنسيق التبديل أو الغياب',
                    style: TextStyle(fontSize: 12, color: p.mutedText),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      _FilterPill(
                        label: 'الكل (${allDept.length})',
                        selected: filter == 'all',
                        activeBg: AppColors.teal700,
                        borderColor: p.tealBorder,
                        fg: p.tealText,
                        onTap: () =>
                            ref.read(directoryFilterProvider.notifier).state =
                                'all',
                      ),
                      _FilterPill(
                        label: 'فيزياء (${dataset.physicsCount})',
                        selected: filter == AppConstants.physicsSpecialty,
                        activeBg: AppColors.sky600,
                        borderColor: p.skyBorder,
                        fg: p.skyText,
                        onTap: () =>
                            ref.read(directoryFilterProvider.notifier).state =
                                AppConstants.physicsSpecialty,
                      ),
                      _FilterPill(
                        label: 'كيمياء (${dataset.chemistryCount})',
                        selected: filter == AppConstants.chemistrySpecialty,
                        activeBg: AppColors.teal600,
                        borderColor: p.tealBorder,
                        fg: p.tealText,
                        onTap: () =>
                            ref.read(directoryFilterProvider.notifier).state =
                                AppConstants.chemistrySpecialty,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
          sliver: SliverList.separated(
            itemCount: filtered.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final teacher = filtered[index];
              return _DirectoryTeacherCard(
                teacher: teacher,
                onSwapTap: () {
                  ref
                      .read(engineSelectionProvider.notifier)
                      .setTeacher(teacher.id);
                  ref.read(activeTabIndexProvider.notifier).state = 1;
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _DirectoryTeacherCard extends StatelessWidget {
  const _DirectoryTeacherCard({required this.teacher, required this.onSwapTap});

  final Teacher teacher;
  final VoidCallback onSwapTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isPhysics = teacher.isPhysics;
    final accent = isPhysics ? AppColors.sky600 : AppColors.teal600;
    final lightBg = isPhysics ? p.skyPillBg : p.tealPillBg;
    final lightFg = isPhysics ? p.skyText : p.tealText;

    return SoftCard(
      padding: const EdgeInsets.all(14),
      topAccentColor: accent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 46,
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: lightBg,
                  borderRadius: BorderRadius.circular(14),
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
                      teacher.formalName,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: p.strongText,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: <Widget>[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: lightBg,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            teacher.specialty,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: lightFg,
                            ),
                          ),
                        ),
                        if (teacher.isDepartmentHead)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: p.goldSoftBg,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'رئيسة القسم',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: p.goldText,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text(
                    '${teacher.weeklyLoad}',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: p.tealText,
                      height: 1,
                    ),
                  ),
                  Text(
                    'حصة • ${teacher.assignedSections.length} صفوف',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: p.mutedText,
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (teacher.phone != null) ...<Widget>[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: p.cardBgAlt,
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: p.subtleBorder),
              ),
              child: Row(
                children: <Widget>[
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      teacher.phone!,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                        color: p.strongText,
                      ),
                    ),
                  ),
                  const Spacer(),
                  InkWell(
                    onTap: () => ExternalLauncher.copyText(
                      context: context,
                      text: teacher.phone!,
                      confirmationMessage: 'تم نسخ رقم ${teacher.formalName}',
                    ),
                    child: Text(
                      '📋 نسخ الرقم',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: p.tealText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
          Text(
            'الفصول المسندة:',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: p.mutedText,
            ),
          ),
          const SizedBox(height: 5),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: <Widget>[
              for (final sec in teacher.assignedSections)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: p.cardBgAlt,
                    borderRadius: BorderRadius.circular(7),
                    border: Border.all(color: p.subtleBorder),
                  ),
                  child: Text(
                    sec,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: p.bodyText,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(height: 1, color: p.divider),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              if (teacher.phone != null) ...<Widget>[
                Expanded(
                  child: FilledButton(
                    onPressed: () => ExternalLauncher.openWhatsApp(
                      context: context,
                      phone: teacher.phone!,
                      message: WhatsappFormatter.buildDirectoryMessage(teacher),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.emerald600,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                    child: const Text(
                      '💬 واتساب',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () => ExternalLauncher.callPhone(
                    context: context,
                    phone: teacher.phone!,
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: p.skyPillBg,
                    foregroundColor: p.skyText,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 9,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                  child: const Text(
                    '📞 اتصال',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              FilledButton(
                onPressed: onSwapTap,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.teal700,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 9,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11),
                  ),
                ),
                child: const Text(
                  '⚡ تبديل',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.activeBg,
    required this.borderColor,
    required this.fg,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color activeBg;
  final Color borderColor;
  final Color fg;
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
          color: selected ? activeBg : p.chipInactiveBg,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: selected ? activeBg : borderColor),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: selected ? Colors.white : fg,
          ),
        ),
      ),
    );
  }
}
