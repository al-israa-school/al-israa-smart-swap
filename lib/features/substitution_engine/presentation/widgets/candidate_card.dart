import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/external_launcher.dart';
import '../../../../core/utils/whatsapp_formatter.dart';
import '../../../schedules/domain/entities/teacher.dart';
import '../../domain/entities/engine_models.dart';

/// Compact candidate card adapting cleanly to Light & Dark themes inside
/// the virtualized engine list.
class CandidateCard extends StatelessWidget {
  const CandidateCard({
    super.key,
    required this.candidate,
    required this.originalTeacher,
    required this.dayIndex,
    required this.date,
    required this.period,
    required this.targetSection,
    required this.onConfirm,
  });

  final SubstituteCandidate candidate;
  final Teacher originalTeacher;
  final int dayIndex;
  final DateTime date;
  final int period;
  final String targetSection;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final teacher = candidate.teacher;
    final dept = candidate.department;
    final bestSwap = candidate.bestSuggestion;
    final isExternal =
        candidate.actionType == SubstitutionActionType.externalSwap;

    final badgeBg = isExternal ? p.amberSoftBg : p.tealPillBg;
    final badgeFg = isExternal ? p.amberText : p.tealText;
    final badgeBorder = isExternal ? p.amberBorder : p.tealBorder;

    final accentHex = AppColors.parseHex(
      dept.accentColorHex,
      fallback: AppColors.teal600,
    );
    final iconBg = p.isDark
        ? accentHex.withValues(alpha: 0.2)
        : AppColors.parseHex(dept.bgColorHex, fallback: AppColors.teal50);
    final iconBorder = p.isDark
        ? accentHex.withValues(alpha: 0.45)
        : AppColors.parseHex(dept.borderColorHex, fallback: AppColors.teal200);

    return Container(
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.subtleBorder),
        boxShadow: p.isDark
            ? const <BoxShadow>[
                BoxShadow(
                  color: Color(0x22000000),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ]
            : const <BoxShadow>[
                BoxShadow(
                  color: Color(0x0A0F172A),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
      ),
      padding: const EdgeInsets.all(13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: iconBorder),
                ),
                child: Text(
                  teacher.isChemPhys ? teacher.specialtyIcon : dept.icon,
                  style: const TextStyle(fontSize: 18),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        Text(
                          teacher.formalName,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: p.strongText,
                          ),
                        ),
                        if (teacher.isDepartmentHead)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: p.goldSoftBg,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'رئيسة القسم',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: p.goldText,
                              ),
                            ),
                          ),
                      ],
                    ),
                    Text(
                      '${dept.shortName} • ${teacher.specialty}',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: p.mutedText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: badgeBorder),
                ),
                child: Text(
                  candidate.actionType.shortBadge,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: badgeFg,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: <Widget>[
              _InfoPill(
                text: 'عبء اليوم: ${candidate.dailyLoad} حصص',
                bg: p.cardBgAlt,
                fg: p.bodyText,
              ),
              if (candidate.teachesSameSection)
                _InfoPill(
                  text: '✓ تدرس نفس الفصل ($targetSection)',
                  bg: p.emeraldPillBg,
                  fg: p.emeraldText,
                )
              else if (candidate.teachesSameGrade)
                _InfoPill(
                  text: '✓ تدرس نفس المرحلة',
                  bg: p.skyPillBg,
                  fg: p.skyText,
                ),
              if (candidate.fairnessCoverageCount > 0)
                _InfoPill(
                  text: 'غطّت سابقاً: ${candidate.fairnessCoverageCount}',
                  bg: p.goldSoftBg,
                  fg: p.goldText,
                ),
            ],
          ),
          const SizedBox(height: 9),
          if (bestSwap != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: p.tealSoftBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: p.tealBorder),
              ),
              child: Text.rich(
                TextSpan(
                  style: TextStyle(
                    fontSize: 11.5,
                    color: p.titleText,
                    height: 1.4,
                  ),
                  children: <InlineSpan>[
                    const TextSpan(
                      text: '🔄 اقتراح تعويض ذكي: ',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                    TextSpan(
                      text:
                          '${bestSwap.dayName} ${bestSwap.periodInfo.compactLabel} (${bestSwap.periodInfo.timeRange}) — صف ',
                    ),
                    TextSpan(
                      text: bestSwap.section,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    if (bestSwap.isSameSection)
                      TextSpan(
                        text: ' (نفس الفصل!)',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: p.emeraldText,
                        ),
                      ),
                  ],
                ),
              ),
            )
          else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: p.cardBgAlt,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: p.subtleBorder),
              ),
              child: Text(
                'لا توجد حصة بديلة متقابلة — يُنفذ كـ احتياط أو باتفاق يدوي',
                style: TextStyle(
                  fontSize: 11,
                  color: p.mutedText,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          const SizedBox(height: 10),
          Divider(height: 1, color: p.divider),
          const SizedBox(height: 9),
          Row(
            children: <Widget>[
              Expanded(
                child: FilledButton(
                  onPressed: onConfirm,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.teal700,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                  child: const Text(
                    '✓ اعتماد وإصدار النموذج',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              if (teacher.phone != null) ...<Widget>[
                const SizedBox(width: 6),
                FilledButton(
                  onPressed: () {
                    final msg = WhatsappFormatter.buildEngineMessage(
                      originalTeacher: originalTeacher,
                      candidate: candidate,
                      dayIndex: dayIndex,
                      date: date,
                      period: period,
                      section: targetSection,
                    );
                    ExternalLauncher.openWhatsApp(
                      context: context,
                      phone: teacher.phone!,
                      message: msg,
                    );
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.emerald600,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 9,
                    ),
                    minimumSize: Size.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                  child: const Text(
                    '💬 واتساب',
                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(width: 6),
                FilledButton(
                  onPressed: () => ExternalLauncher.callPhone(
                    context: context,
                    phone: teacher.phone!,
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: p.skyPillBg,
                    foregroundColor: p.skyText,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 9,
                    ),
                    minimumSize: Size.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                  child: const Text('📞', style: TextStyle(fontSize: 13)),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.text, required this.bg, required this.fg});

  final String text;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: fg),
      ),
    );
  }
}
