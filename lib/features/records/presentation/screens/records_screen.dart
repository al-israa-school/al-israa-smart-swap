import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/external_launcher.dart';
import '../../../../core/utils/whatsapp_formatter.dart';
import '../../../../core/widgets/horizontal_bar_chart.dart';
import '../../../../core/widgets/soft_card.dart';
import '../../../schedules/presentation/providers/schedule_providers.dart';
import '../../../substitution_engine/domain/entities/engine_models.dart';
import '../../../substitution_engine/domain/entities/substitution_record.dart';
import '../../../substitution_engine/presentation/providers/engine_providers.dart';

/// Tab 5: Persistent Records log, external compensation tracking, CSV Excel
/// export, WhatsApp summary copy, and department fairness chart.
class RecordsScreen extends ConsumerWidget {
  const RecordsScreen({super.key});

  Future<void> _exportCsv(
    BuildContext context,
    List<SubstitutionRecord> records,
  ) async {
    if (records.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لا توجد سجلات لتصديرها حالياً')),
      );
      return;
    }
    try {
      final csv = WhatsappFormatter.buildRecordsCsv(records);
      final csvBytes = Uint8List.fromList(utf8.encode(csv));
      final dateStamp = DateTime.now().toIso8601String().split('T').first;

      await Share.shareXFiles(
        <XFile>[
          XFile.fromData(
            csvBytes,
            mimeType: 'text/csv',
            name: 'al_israa_substitutions_$dateStamp.csv',
          ),
        ],
        subject: 'سجل التبديل والاحتياط — ثانوية الإسراء للبنات',
      );
    } on Exception {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذّر تصدير ملف Excel حالياً')),
        );
      }
    }
  }

  Future<void> _confirmClearAll(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          'مسح جميع السجلات',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        content: const Text(
          'هل أنتِ متأكدة من مسح جميع سجلات التبديل والاحتياط المحفوظة على هذا الجهاز؟',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.rose700),
            child: const Text('نعم، مسح السجل'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(recordsProvider.notifier).clearAll();
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('تم مسح السجل بالكامل')));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final dataset = ref.watch(schoolDatasetProvider);
    final records = ref.watch(recordsProvider);
    final filter = ref.watch(recordFilterProvider);
    final fairnessCounts = ref.watch(fairnessCountsProvider);

    final filtered = records
        .where((r) => r.matchesFilter(filter))
        .toList(growable: false);

    final physicsColor = p.isDark ? const Color(0xFF38BDF8) : AppColors.sky600;
    final chemColor = p.isDark ? const Color(0xFF2DD4BF) : AppColors.teal600;
    final maxFairness = dataset.chemPhysTeachers.fold<int>(1, (max, t) {
      final count = fairnessCounts[t.id] ?? 0;
      return count > max ? count : max;
    });

    final fairnessData = dataset.chemPhysTeachers
        .map(
          (t) => BarChartDatum(
            label: t.name,
            value: fairnessCounts[t.id] ?? 0,
            color: t.isPhysics ? physicsColor : chemColor,
            trailingText: '${fairnessCounts[t.id] ?? 0} حصة',
          ),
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
                    '📝 سجل التبديلات والاحتياط وتتبع التعويض',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: p.titleText,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'يُحفظ السجل محلياً على الجهاز بدون إنترنت مع إمكانية التصدير إلى Excel (CSV) ونسخ ملخص واتساب لرئيسة القسم',
                    style: TextStyle(fontSize: 11.5, color: p.mutedText),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      FilledButton(
                        onPressed: () async {
                          await ref
                              .read(recordsProvider.notifier)
                              .seedDemoRecords(dataset);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('تم تحميل أمثلة توضيحية للعرض'),
                              ),
                            );
                          }
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: p.goldSoftBg,
                          foregroundColor: p.goldText,
                          side: const BorderSide(color: AppColors.gold400),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(11),
                          ),
                        ),
                        child: const Text(
                          'تحميل أمثلة للعرض',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      FilledButton(
                        onPressed: () {
                          if (records.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('السجل فارغ حالياً'),
                              ),
                            );
                            return;
                          }
                          final summary =
                              WhatsappFormatter.buildRecordsSummaryForHead(
                                records,
                              );
                          ExternalLauncher.copyText(
                            context: context,
                            text: summary,
                            confirmationMessage:
                                'تم نسخ ملخص السجل الجاهز لواتساب رئيسة القسم',
                          );
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.emerald600,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(11),
                          ),
                        ),
                        child: const Text(
                          '📋 نسخ ملخص واتساب',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      FilledButton(
                        onPressed: () => _exportCsv(context, records),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.teal700,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(11),
                          ),
                        ),
                        child: const Text(
                          '⬇️ تصدير Excel',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      if (records.isNotEmpty)
                        FilledButton(
                          onPressed: () => _confirmClearAll(context, ref),
                          style: FilledButton.styleFrom(
                            backgroundColor: p.roseSoftBg,
                            foregroundColor: p.roseText,
                            side: BorderSide(color: p.roseBorder),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(11),
                            ),
                          ),
                          child: const Text(
                            'مسح السجل',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          sliver: SliverToBoxAdapter(
            child: SizedBox(
              height: 36,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: <Widget>[
                  for (final f in RecordFilter.values)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 6),
                      child: ChoiceChip(
                        label: Text(f.arabicLabel),
                        selected: filter == f,
                        onSelected: (_) =>
                            ref.read(recordFilterProvider.notifier).state = f,
                        selectedColor: AppColors.teal700,
                        backgroundColor: p.chipInactiveBg,
                        labelStyle: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: filter == f ? Colors.white : p.bodyText,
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
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            sliver: SliverToBoxAdapter(
              child: SoftCard(
                child: Column(
                  children: <Widget>[
                    const Text('📭', style: TextStyle(fontSize: 32)),
                    const SizedBox(height: 6),
                    Text(
                      'لا توجد سجلات مطابقة حالياً',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: p.titleText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'اعتمدي تبديلاً أو احتياطاً من المحرّك الذكي، أو انقري "تحميل أمثلة للعرض" لتجربة تتبع التعويضات.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: p.mutedText),
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            sliver: SliverList.separated(
              itemCount: filtered.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final rec = filtered[index];
                return _RecordCard(
                  record: rec,
                  onToggleCompensated:
                      rec.actionType == SubstitutionActionType.externalSwap
                      ? () => ref
                            .read(recordsProvider.notifier)
                            .toggleCompensationStatus(rec.id)
                      : null,
                  onReprint: () {
                    ref.read(selectedPrintRecordProvider.notifier).state = rec;
                    ref.read(activeTabIndexProvider.notifier).state = 5;
                  },
                  onDelete: () =>
                      ref.read(recordsProvider.notifier).deleteRecord(rec.id),
                );
              },
            ),
          ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
          sliver: SliverToBoxAdapter(
            child: SoftCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'عدالة التوزيع بين معلمات القسم',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: p.titleText,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'عدد الحصص التي غطّتها كل معلمة حتى الآن',
                    style: TextStyle(fontSize: 11.5, color: p.mutedText),
                  ),
                  const SizedBox(height: 12),
                  HorizontalBarChart(items: fairnessData, maxValue: maxFairness),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _RecordCard extends StatelessWidget {
  const _RecordCard({
    required this.record,
    required this.onReprint,
    required this.onDelete,
    this.onToggleCompensated,
  });

  final SubstitutionRecord record;
  final VoidCallback? onToggleCompensated;
  final VoidCallback onReprint;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isExternal =
        record.actionType == SubstitutionActionType.externalSwap;
    final badgeBg = isExternal
        ? (record.isCompletedCompensation ? p.emeraldPillBg : p.amberSoftBg)
        : p.tealPillBg;
    final badgeFg = isExternal
        ? (record.isCompletedCompensation ? p.emeraldText : p.amberText)
        : p.tealText;

    return SoftCard(
      padding: const EdgeInsets.all(13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  '${record.dayName} • ${record.periodInfo.compactLabel} (${record.section})',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: p.titleText,
                  ),
                ),
              ),
              Text(
                record.formattedDate,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: p.mutedText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'المعلمة الأصلية',
                      style: TextStyle(fontSize: 10, color: p.mutedText),
                    ),
                    Text(
                      record.originalTeacherName,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: p.strongText,
                      ),
                    ),
                    Text(
                      record.subject,
                      style: TextStyle(fontSize: 10.5, color: p.mutedText),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Icon(
                  Icons.arrow_back_rounded,
                  size: 18,
                  color: p.tealText,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'المعلمة البديلة',
                      style: TextStyle(fontSize: 10, color: p.mutedText),
                    ),
                    Text(
                      record.substituteTeacherName,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: p.strongText,
                      ),
                    ),
                    Text(
                      record.substituteDepartmentName,
                      style: TextStyle(fontSize: 10.5, color: p.mutedText),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  record.statusBadgeLabel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: badgeFg,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: p.cardBgAlt,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'التعويض: ${record.compensationSummary}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: p.bodyText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Divider(height: 1, color: p.divider),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              if (onToggleCompensated != null) ...<Widget>[
                Expanded(
                  child: FilledButton(
                    onPressed: onToggleCompensated,
                    style: FilledButton.styleFrom(
                      backgroundColor: record.isCompletedCompensation
                          ? p.amberSoftBg
                          : AppColors.emerald600,
                      foregroundColor: record.isCompletedCompensation
                          ? p.amberText
                          : Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      record.isCompletedCompensation
                          ? 'إعادة إلى معلق ⏳'
                          : '✓ تأكيد تم التعويض',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
              ] else
                const Spacer(),
              FilledButton.icon(
                onPressed: onReprint,
                style: FilledButton.styleFrom(
                  backgroundColor: p.tealPillBg,
                  foregroundColor: p.tealText,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  minimumSize: Size.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: const Icon(Icons.print_rounded, size: 15),
                label: const Text(
                  'طباعة',
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(width: 6),
              IconButton(
                onPressed: onDelete,
                tooltip: 'حذف السجل',
                style: IconButton.styleFrom(
                  backgroundColor: p.roseSoftBg,
                  foregroundColor: p.roseText,
                  padding: const EdgeInsets.all(7),
                  minimumSize: const Size(34, 34),
                ),
                icon: const Icon(Icons.delete_outline_rounded, size: 17),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
