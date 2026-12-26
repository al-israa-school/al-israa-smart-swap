import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/soft_card.dart';
import '../../../substitution_engine/domain/entities/substitution_record.dart';
import '../../../substitution_engine/presentation/providers/engine_providers.dart';
import '../../data/pdf/official_form_pdf_service.dart';

final officialFormPdfServiceProvider = Provider<OfficialFormPdfService>((ref) {
  return OfficialFormPdfService();
});

/// Tab 6: Live Dual A4 Official Form Preview with native iOS/Android
/// Print (AirPrint / Android Print) and PDF Share export.
class OfficialFormScreen extends ConsumerStatefulWidget {
  const OfficialFormScreen({super.key});

  @override
  ConsumerState<OfficialFormScreen> createState() => _OfficialFormScreenState();
}

class _OfficialFormScreenState extends ConsumerState<OfficialFormScreen> {
  bool _busy = false;

  Future<void> _handlePrint(
    SubstitutionRecord? record,
    bool dualCopy,
  ) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(officialFormPdfServiceProvider)
          .printForm(record: record, dualCopy: dualCopy);
    } on Exception {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذّر فتح نافذة الطباعة حالياً')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _handleSharePdf(
    SubstitutionRecord? record,
    bool dualCopy,
  ) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(officialFormPdfServiceProvider)
          .shareFormPdf(record: record, dualCopy: dualCopy);
    } on Exception {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذّر مشاركة ملف PDF حالياً')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final record = ref.watch(selectedPrintRecordProvider);
    final dualCopy = ref.watch(dualCopyPreviewProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: <Widget>[
        SoftCard(
          borderColor: p.tealBorder,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                '🖨️ النموذج الرسمي المزدوج للطباعة',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: p.titleText,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'مستوحى من نموذج تبديل الحصة المعتمد في ثانوية الإسراء للبنات — نسختان في ورقة A4 واحدة (رئيسة القسم + الإدارة المدرسية)',
                style: TextStyle(fontSize: 11.5, color: p.mutedText),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  FilledButton.icon(
                    onPressed: _busy
                        ? null
                        : () => _handlePrint(record, dualCopy),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.teal700,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                    icon: _busy
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.print_rounded, size: 17),
                    label: const Text(
                      'طباعة / حفظ PDF',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: _busy
                        ? null
                        : () => _handleSharePdf(record, dualCopy),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.gold500,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                    icon: const Icon(Icons.share_rounded, size: 17),
                    label: const Text(
                      'مشاركة PDF جاهز للطباعة',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (record != null)
                    OutlinedButton(
                      onPressed: () =>
                          ref.read(selectedPrintRecordProvider.notifier).state =
                              null,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: p.bodyText,
                        side: BorderSide(color: p.subtleBorder),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(11),
                        ),
                      ),
                      child: const Text(
                        'تفريغ (نسخة فارغة)',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  Switch(
                    value: dualCopy,
                    activeThumbColor: AppColors.teal500,
                    onChanged: (v) =>
                        ref.read(dualCopyPreviewProvider.notifier).state = v,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      'عرض وطباعة نسختين معاً في ورقة A4 واحدة',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: p.titleText,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        RepaintBoundary(
          child: _OfficialFormSheetPreview(
            copyTitle: 'نسخة رئيسة القسم',
            record: record,
          ),
        ),
        if (dualCopy) ...<Widget>[
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: <Widget>[
                Expanded(child: Divider(color: AppColors.slate400)),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    '✂ خط القص — تُطبع النسختان معاً في ورقة A4 واحدة',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.slate500,
                    ),
                  ),
                ),
                Expanded(child: Divider(color: AppColors.slate400)),
              ],
            ),
          ),
          RepaintBoundary(
            child: _OfficialFormSheetPreview(
              copyTitle: 'نسخة الإدارة المدرسية',
              record: record,
            ),
          ),
        ],
      ],
    );
  }
}

class _OfficialFormSheetPreview extends StatelessWidget {
  const _OfficialFormSheetPreview({
    required this.copyTitle,
    required this.record,
  });

  final String copyTitle;
  final SubstitutionRecord? record;

  @override
  Widget build(BuildContext context) {
    final hasRecord = record != null;
    final compSlot = record?.compensationSlot;

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color(0xFFE8F8F9),
            Colors.white,
            Colors.white,
            Color(0xFFEAF7F8),
          ],
          stops: <double>[0.0, 0.14, 0.86, 1.0],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.teal600, width: 2.5),
        boxShadow: kIsWeb
            ? null
            : const <BoxShadow>[
                BoxShadow(
                  color: Color(0x180D7377),
                  blurRadius: 14,
                  offset: Offset(0, 4),
                ),
              ],
      ),
      padding: const EdgeInsets.all(5),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: AppColors.gold500, width: 1.4),
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // Top bar: School logo + ministry + copy pill
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: 48,
                  height: 48,
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.gold500, width: 1.8),
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/images/school_logo.png',
                      fit: BoxFit.contain,
                      cacheWidth: 144,
                      cacheHeight: 144,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '${AppConstants.ministry} • ${AppConstants.district}',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.teal900,
                        ),
                      ),
                      Text(
                        AppConstants.schoolName,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.slate700,
                        ),
                      ),
                      Text(
                        AppConstants.departmentName,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.gold600,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.teal700,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: AppColors.gold400),
                      ),
                      child: Text(
                        copyTitle,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      hasRecord ? record!.statusBadgeLabel : 'نسخة رسمية فارغة',
                      style: const TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.slate500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            // Official Title Banner
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: <Color>[
                      Color(0xFFC9EBE9),
                      Color(0xFFDFF5F4),
                      Color(0xFFC9EBE9),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppColors.gold500, width: 1.8),
                ),
                child: const Text(
                  'نموذج تبديل حصة دراسية',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF094447),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Form metadata fields
            _FormFieldTile(
              label: 'اسم المعلمة:',
              value: hasRecord ? record!.originalTeacherName : '',
            ),
            const SizedBox(height: 6),
            const _FormFieldTile(
              label: 'القسم:',
              value: AppConstants.departmentShort,
            ),
            const SizedBox(height: 6),
            _FormFieldTile(
              label: 'اسم المعلمة البديلة:',
              value: hasRecord
                  ? '${record!.substituteTeacherName} (${record!.substituteDepartmentName})'
                  : '',
            ),
            const SizedBox(height: 6),
            _FormFieldTile(
              label: 'اليوم والتاريخ:',
              value: hasRecord
                  ? '${record!.dayName} — ${record!.formattedDate}'
                  : '........ / ........ / 2026',
            ),
            const SizedBox(height: 6),
            Row(
              children: <Widget>[
                Expanded(
                  child: _FormFieldTile(
                    label: 'الصف / الشعبة:',
                    value: hasRecord ? record!.section : '',
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _FormFieldTile(
                    label: 'المادة:',
                    value: hasRecord ? record!.subject : '',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            // Comparison Table with merged 2-group top header
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: 468,
                child: Column(
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.teal600,
                              border: Border.all(color: AppColors.teal700),
                            ),
                            child: const _PreviewHeaderCell('الحصة الأصلية'),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.teal600,
                              border: Border.all(color: AppColors.teal700),
                            ),
                            child: const _PreviewHeaderCell(
                              'الحصة البديلة / التعويض',
                            ),
                          ),
                        ),
                      ],
                    ),
                    Table(
                      defaultVerticalAlignment:
                          TableCellVerticalAlignment.middle,
                      columnWidths: const <int, TableColumnWidth>{
                        0: FixedColumnWidth(78),
                        1: FixedColumnWidth(86),
                        2: FixedColumnWidth(70),
                        3: FixedColumnWidth(78),
                        4: FixedColumnWidth(86),
                        5: FixedColumnWidth(70),
                      },
                      border: TableBorder.all(color: const Color(0xFFB9D7DA)),
                      children: <TableRow>[
                        const TableRow(
                          decoration: BoxDecoration(color: AppColors.gold100),
                          children: <Widget>[
                            _PreviewSubHeaderCell('رقم الحصة'),
                            _PreviewSubHeaderCell('وقت الحصة'),
                            _PreviewSubHeaderCell('الفصل / القاعة'),
                            _PreviewSubHeaderCell('رقم الحصة'),
                            _PreviewSubHeaderCell('وقت الحصة'),
                            _PreviewSubHeaderCell('الفصل / القاعة'),
                          ],
                        ),
                        TableRow(
                          decoration: const BoxDecoration(color: Colors.white),
                          children: <Widget>[
                            _PreviewValueCell(
                              hasRecord ? record!.periodInfo.shortLabel : ' ',
                            ),
                            _PreviewValueCell(
                              hasRecord ? record!.periodInfo.timeRange : ' ',
                            ),
                            _PreviewValueCell(
                              hasRecord ? record!.section : ' ',
                            ),
                            _PreviewValueCell(
                              compSlot != null
                                  ? '${compSlot.dayName} — ${compSlot.periodInfo.compactLabel}'
                                  : (hasRecord
                                        ? record!.compensationSummary
                                        : ' '),
                            ),
                            _PreviewValueCell(
                              compSlot != null
                                  ? compSlot.periodInfo.timeRange
                                  : ' ',
                            ),
                            _PreviewValueCell(
                              compSlot != null ? compSlot.section : ' ',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            _FormFieldTile(
              label: 'سبب التبديل:',
              value: hasRecord ? record!.reason : '',
            ),
            const SizedBox(height: 12),
            const Divider(color: AppColors.gold400),
            const SizedBox(height: 8),
            const Row(
              children: <Widget>[
                Expanded(
                  child: _SignaturePreview(
                    title: 'رئيسة القسم',
                    subtitle: AppConstants.departmentHead,
                  ),
                ),
                SizedBox(
                  height: 46,
                  child: VerticalDivider(color: AppColors.gold400),
                ),
                Expanded(
                  child: _SignaturePreview(
                    title: 'المديرة المساعدة',
                    subtitle: 'للشؤون التعليمية',
                  ),
                ),
                SizedBox(
                  height: 46,
                  child: VerticalDivider(color: AppColors.gold400),
                ),
                Expanded(
                  child: _SignaturePreview(
                    title: 'مديرة المدرسة',
                    subtitle: AppConstants.principal,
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

class _FormFieldTile extends StatelessWidget {
  const _FormFieldTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.gold400.withValues(alpha: 0.75)),
      ),
      child: Row(
        children: <Widget>[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: <Color>[Color(0xFFD0EFF1), Color(0xFFE5F7F8)],
              ),
              borderRadius: BorderRadius.circular(7),
            ),
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: Color(0xFF094447),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: AppColors.slate900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewHeaderCell extends StatelessWidget {
  const _PreviewHeaderCell(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _PreviewSubHeaderCell extends StatelessWidget {
  const _PreviewSubHeaderCell(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 4),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: AppColors.inkPrimary,
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _PreviewValueCell extends StatelessWidget {
  const _PreviewValueCell(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: AppColors.slate900,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _SignaturePreview extends StatelessWidget {
  const _SignaturePreview({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
            color: AppColors.teal900,
          ),
        ),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: AppColors.slate700,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          height: 1,
          margin: const EdgeInsets.symmetric(horizontal: 10),
          color: AppColors.slate400,
        ),
      ],
    );
  }
}
