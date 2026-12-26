import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../substitution_engine/domain/entities/substitution_record.dart';

/// Offline A4 Portrait PDF generator for the official Al-Israa Secondary School
/// dual-copy substitution form. Caches loaded Cairo fonts & PNG logo in memory
/// so repeated print/share calls finish in milliseconds.
class OfficialFormPdfService {
  OfficialFormPdfService({AssetBundle? bundle})
    : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  pw.Font? _regularFont;
  pw.Font? _boldFont;
  pw.MemoryImage? _logoImage;

  static const PdfColor _tealMain = PdfColor.fromInt(0xFF0D7377);
  static const PdfColor _tealDark = PdfColor.fromInt(0xFF094447);
  static const PdfColor _tealSoft = PdfColor.fromInt(0xFFE8F8F9);
  static const PdfColor _tealLabel = PdfColor.fromInt(0xFFD0EFF1);
  static const PdfColor _goldMain = PdfColor.fromInt(0xFFC9972C);
  static const PdfColor _goldSoft = PdfColor.fromInt(0xFFFBF3DC);
  static const PdfColor _slateText = PdfColor.fromInt(0xFF1E293B);
  static const PdfColor _slateMuted = PdfColor.fromInt(0xFF64748B);
  static const PdfColor _tableBorder = PdfColor.fromInt(0xFFB9D7DA);

  Future<void> _ensureAssetsLoaded() async {
    if (_regularFont != null && _boldFont != null && _logoImage != null) {
      return;
    }
    final regularData = await _bundle.load('assets/fonts/Cairo-Regular.ttf');
    final boldData = await _bundle.load('assets/fonts/Cairo-Bold.ttf');
    final logoData = await _bundle.load('assets/images/school_logo.png');

    _regularFont = pw.Font.ttf(regularData);
    _boldFont = pw.Font.ttf(boldData);
    _logoImage = pw.MemoryImage(logoData.buffer.asUint8List());
  }

  /// Generates raw A4 Portrait PDF bytes containing either two identical official
  /// copies separated by a cut line (default) or a single copy.
  Future<Uint8List> buildPdfBytes({
    required SubstitutionRecord? record,
    required bool dualCopy,
  }) async {
    await _ensureAssetsLoaded();

    final pdf = pw.Document(
      title: 'نموذج تبديل حصة دراسية — ${AppConstants.schoolName}',
      author: AppConstants.departmentName,
    );

    final theme = pw.ThemeData.withFont(
      base: _regularFont!,
      bold: _boldFont!,
    );

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(18),
        theme: theme,
        textDirection: pw.TextDirection.rtl,
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: <pw.Widget>[
              _buildFormCopy(
                copyTitle: 'نسخة رئيسة القسم',
                record: record,
              ),
              if (dualCopy) ...<pw.Widget>[
                pw.SizedBox(height: 8),
                _buildCutLine(),
                pw.SizedBox(height: 8),
                _buildFormCopy(
                  copyTitle: 'نسخة الإدارة المدرسية',
                  record: record,
                ),
              ],
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  /// Opens native iOS AirPrint / Android Print dialog.
  Future<void> printForm({
    required SubstitutionRecord? record,
    required bool dualCopy,
  }) async {
    final dateTag = record?.dateIso ?? DateTime.now().toIso8601String().split('T').first;
    await Printing.layoutPdf(
      name: 'نموذج_تبديل_ثانوية_الإسراء_$dateTag.pdf',
      format: PdfPageFormat.a4,
      onLayout: (_) => buildPdfBytes(record: record, dualCopy: dualCopy),
    );
  }

  /// Opens native iOS Share Sheet / Android Share Intent with the A4 PDF file.
  Future<void> shareFormPdf({
    required SubstitutionRecord? record,
    required bool dualCopy,
  }) async {
    final bytes = await buildPdfBytes(record: record, dualCopy: dualCopy);
    final dateTag = record?.dateIso ?? DateTime.now().toIso8601String().split('T').first;
    await Printing.sharePdf(
      bytes: bytes,
      filename: 'نموذج_تبديل_ثانوية_الإسراء_$dateTag.pdf',
    );
  }

  pw.Widget _buildCutLine() {
    return pw.Row(
      children: <pw.Widget>[
        pw.Expanded(
          child: pw.Divider(
            color: _slateMuted,
            thickness: 0.9,
            borderStyle: pw.BorderStyle.dashed,
          ),
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(horizontal: 8),
          child: pw.Text(
            'خط القص — تُطبع النسختان معاً في ورقة A4 واحدة',
            style: const pw.TextStyle(fontSize: 8.5, color: _slateMuted),
          ),
        ),
        pw.Expanded(
          child: pw.Divider(
            color: _slateMuted,
            thickness: 0.9,
            borderStyle: pw.BorderStyle.dashed,
          ),
        ),
      ],
    );
  }

  pw.Widget _buildFormCopy({
    required String copyTitle,
    required SubstitutionRecord? record,
  }) {
    final hasRecord = record != null;
    final originalName = hasRecord ? record.originalTeacherName : '';
    final subName = hasRecord
        ? '${record.substituteTeacherName} (${record.substituteDepartmentName})'
        : '';
    final dateValue = hasRecord
        ? '${record.dayName} — ${record.formattedDate}'
        : '........ / ........ / 2026';
    final section = hasRecord ? record.section : '';
    final subject = hasRecord ? record.subject : '';
    final reason = hasRecord ? record.reason : '';
    final subtitleStatus = hasRecord
        ? record.statusBadgeLabel
        : 'نسخة رسمية فارغة';

    final origPeriodText = hasRecord ? record.periodInfo.shortLabel : ' ';
    final origTimeText = hasRecord ? record.periodInfo.timeRange : ' ';
    final origSecText = hasRecord ? record.section : ' ';

    final compSlot = record?.compensationSlot;
    final compPeriodText = compSlot != null
        ? '${compSlot.dayName} — ${compSlot.periodInfo.compactLabel}'
        : (hasRecord ? record.compensationSummary : ' ');
    final compTimeText = compSlot != null ? compSlot.periodInfo.timeRange : ' ';
    final compSecText = compSlot != null ? compSlot.section : ' ';

    return pw.Container(
      decoration: pw.BoxDecoration(
        color: PdfColors.white,
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(12)),
        border: pw.Border.all(color: _tealMain, width: 2.2),
      ),
      padding: const pw.EdgeInsets.all(4),
      child: pw.Container(
        decoration: pw.BoxDecoration(
          borderRadius: const pw.BorderRadius.all(pw.Radius.circular(9)),
          border: pw.Border.all(color: _goldMain, width: 1.1),
        ),
        padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: <pw.Widget>[
            // Top header row
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: <pw.Widget>[
                pw.Row(
                  children: <pw.Widget>[
                    pw.Container(
                      width: 40,
                      height: 40,
                      padding: const pw.EdgeInsets.all(2),
                      decoration: pw.BoxDecoration(
                        shape: pw.BoxShape.circle,
                        border: pw.Border.all(color: _goldMain, width: 1.5),
                      ),
                      child: pw.ClipOval(
                        child: pw.Image(_logoImage!, fit: pw.BoxFit.contain),
                      ),
                    ),
                    pw.SizedBox(width: 7),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: <pw.Widget>[
                        pw.Text(
                          '${AppConstants.ministry} • ${AppConstants.district}',
                          style: const pw.TextStyle(
                            fontSize: 8.5,
                            fontWeight: pw.FontWeight.bold,
                            color: _tealDark,
                          ),
                        ),
                        pw.Text(
                          AppConstants.schoolName,
                          style: const pw.TextStyle(
                            fontSize: 8.5,
                            fontWeight: pw.FontWeight.bold,
                            color: _slateText,
                          ),
                        ),
                        pw.Text(
                          AppConstants.departmentName,
                          style: const pw.TextStyle(
                            fontSize: 8,
                            fontWeight: pw.FontWeight.bold,
                            color: _goldMain,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 5,
                  ),
                  decoration: pw.BoxDecoration(
                    color: _tealSoft,
                    borderRadius: const pw.BorderRadius.all(
                      pw.Radius.circular(99),
                    ),
                    border: pw.Border.all(color: _goldMain, width: 1.4),
                  ),
                  child: pw.Text(
                    'نموذج تبديل حصة دراسية',
                    style: const pw.TextStyle(
                      fontSize: 11.5,
                      fontWeight: pw.FontWeight.bold,
                      color: _tealDark,
                    ),
                  ),
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: <pw.Widget>[
                    pw.Container(
                      padding: const pw.EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3,
                      ),
                      decoration: pw.BoxDecoration(
                        color: _tealMain,
                        borderRadius: const pw.BorderRadius.all(
                          pw.Radius.circular(99),
                        ),
                        border: pw.Border.all(color: _goldMain, width: 0.8),
                      ),
                      child: pw.Text(
                        copyTitle,
                        style: const pw.TextStyle(
                          fontSize: 8.5,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.white,
                        ),
                      ),
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text(
                      subtitleStatus,
                      style: const pw.TextStyle(
                        fontSize: 7.5,
                        fontWeight: pw.FontWeight.bold,
                        color: _slateMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 9),
            // 2-column metadata grid (3 rows)
            _buildFieldRow('اسم المعلمة:', originalName, 'القسم:', AppConstants.departmentShort),
            pw.SizedBox(height: 5),
            _buildFieldRow('اسم المعلمة البديلة:', subName, 'اليوم والتاريخ:', dateValue),
            pw.SizedBox(height: 5),
            _buildFieldRow('الصف / الشعبة:', section, 'المادة:', subject),
            pw.SizedBox(height: 8),
            // Official 6-column comparison table with merged 2-group top header
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: <pw.Widget>[
                pw.Row(
                  children: <pw.Widget>[
                    pw.Expanded(
                      child: pw.Container(
                        decoration: pw.BoxDecoration(
                          color: _tealMain,
                          border: pw.Border.all(color: _tealDark, width: 0.8),
                        ),
                        padding: const pw.EdgeInsets.symmetric(vertical: 4),
                        alignment: pw.Alignment.center,
                        child: pw.Text(
                          'الحصة الأصلية',
                          style: const pw.TextStyle(
                            fontSize: 8.5,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.white,
                          ),
                        ),
                      ),
                    ),
                    pw.Expanded(
                      child: pw.Container(
                        decoration: pw.BoxDecoration(
                          color: _tealMain,
                          border: pw.Border.all(color: _tealDark, width: 0.8),
                        ),
                        padding: const pw.EdgeInsets.symmetric(vertical: 4),
                        alignment: pw.Alignment.center,
                        child: pw.Text(
                          'الحصة البديلة / التعويض',
                          style: const pw.TextStyle(
                            fontSize: 8.5,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                pw.Table(
                  columnWidths: const <int, pw.TableColumnWidth>{
                    0: pw.FlexColumnWidth(1),
                    1: pw.FlexColumnWidth(1),
                    2: pw.FlexColumnWidth(1),
                    3: pw.FlexColumnWidth(1),
                    4: pw.FlexColumnWidth(1),
                    5: pw.FlexColumnWidth(1),
                  },
                  border: pw.TableBorder.all(color: _tableBorder, width: 0.8),
                  children: <pw.TableRow>[
                    pw.TableRow(
                      children: <pw.Widget>[
                        _tableSubHeader('رقم الحصة'),
                        _tableSubHeader('وقت الحصة'),
                        _tableSubHeader('الفصل / القاعة'),
                        _tableSubHeader('رقم الحصة'),
                        _tableSubHeader('وقت الحصة'),
                        _tableSubHeader('الفصل / القاعة'),
                      ],
                    ),
                    pw.TableRow(
                      children: <pw.Widget>[
                        _tableValueCell(origPeriodText),
                        _tableValueCell(origTimeText),
                        _tableValueCell(origSecText),
                        _tableValueCell(compPeriodText),
                        _tableValueCell(compTimeText),
                        _tableValueCell(compSecText),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 7),
            // Reason row
            pw.Container(
              padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              decoration: pw.BoxDecoration(
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(7)),
                border: pw.Border.all(color: _goldMain, width: 0.8),
              ),
              child: pw.Row(
                children: <pw.Widget>[
                  _labelBox('سبب التبديل:'),
                  pw.SizedBox(width: 6),
                  pw.Expanded(
                    child: pw.Text(
                      reason,
                      style: const pw.TextStyle(
                        fontSize: 9,
                        fontWeight: pw.FontWeight.bold,
                        color: _slateText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 10),
            pw.Divider(color: _goldMain, thickness: 0.7),
            pw.SizedBox(height: 6),
            // 3 Signature columns
            pw.Row(
              children: <pw.Widget>[
                pw.Expanded(
                  child: _signatureBlock(
                    'رئيسة القسم',
                    AppConstants.departmentHead,
                  ),
                ),
                pw.Container(
                  width: 0.7,
                  height: 44,
                  color: _goldMain,
                ),
                pw.Expanded(
                  child: _signatureBlock(
                    'المديرة المساعدة',
                    'للشؤون التعليمية',
                  ),
                ),
                pw.Container(
                  width: 0.7,
                  height: 44,
                  color: _goldMain,
                ),
                pw.Expanded(
                  child: _signatureBlock(
                    'مديرة المدرسة',
                    AppConstants.principal,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  pw.Widget _buildFieldRow(
    String label1,
    String value1,
    String label2,
    String value2,
  ) {
    return pw.Row(
      children: <pw.Widget>[
        pw.Expanded(child: _fieldBox(label1, value1)),
        pw.SizedBox(width: 7),
        pw.Expanded(child: _fieldBox(label2, value2)),
      ],
    );
  }

  pw.Widget _fieldBox(String label, String value) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 3.5),
      decoration: pw.BoxDecoration(
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(7)),
        border: pw.Border.all(color: _goldMain, width: 0.8),
      ),
      child: pw.Row(
        children: <pw.Widget>[
          _labelBox(label),
          pw.SizedBox(width: 5),
          pw.Expanded(
            child: pw.Text(
              value,
              maxLines: 1,
              style: const pw.TextStyle(
                fontSize: 8.5,
                fontWeight: pw.FontWeight.bold,
                color: _slateText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _labelBox(String text) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: const pw.BoxDecoration(
        color: _tealLabel,
        borderRadius: pw.BorderRadius.all(pw.Radius.circular(5)),
      ),
      child: pw.Text(
        text,
        style: const pw.TextStyle(
          fontSize: 8,
          fontWeight: pw.FontWeight.bold,
          color: _tealDark,
        ),
      ),
    );
  }

  pw.Widget _tableSubHeader(String text) {
    return pw.Container(
      color: _goldSoft,
      padding: const pw.EdgeInsets.symmetric(vertical: 3.5, horizontal: 3),
      alignment: pw.Alignment.center,
      child: pw.Text(
        text,
        style: const pw.TextStyle(
          fontSize: 7.5,
          fontWeight: pw.FontWeight.bold,
          color: _slateText,
        ),
      ),
    );
  }

  pw.Widget _tableValueCell(String text) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(vertical: 5, horizontal: 3),
      alignment: pw.Alignment.center,
      child: pw.Text(
        text,
        style: const pw.TextStyle(
          fontSize: 8.5,
          fontWeight: pw.FontWeight.bold,
          color: _slateText,
        ),
      ),
    );
  }

  pw.Widget _signatureBlock(String role, String name) {
    return pw.Column(
      children: <pw.Widget>[
        pw.Text(
          role,
          style: const pw.TextStyle(
            fontSize: 8.5,
            fontWeight: pw.FontWeight.bold,
            color: _tealDark,
          ),
        ),
        pw.Text(
          name,
          style: const pw.TextStyle(
            fontSize: 8,
            fontWeight: pw.FontWeight.bold,
            color: _slateText,
          ),
        ),
        pw.SizedBox(height: 14),
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(horizontal: 14),
          child: pw.Divider(
            color: _slateMuted,
            thickness: 0.7,
            borderStyle: pw.BorderStyle.dotted,
          ),
        ),
      ],
    );
  }
}
