import '../../features/schedules/domain/entities/teacher.dart';
import '../../features/substitution_engine/domain/entities/engine_models.dart';
import '../../features/substitution_engine/domain/entities/substitution_record.dart';
import '../constants/app_constants.dart';
import 'arabic_date_formatter.dart';

/// Builds exact WhatsApp coordination messages and UTF-8 Excel CSV exports
/// matching the official Chemistry & Physics department templates.
abstract final class WhatsappFormatter {
  static String buildEngineMessage({
    required Teacher originalTeacher,
    required SubstituteCandidate candidate,
    required int dayIndex,
    required DateTime date,
    required int period,
    required String section,
  }) {
    final periodInfo = AppConstants.periodInfo(period);
    final dayName = AppConstants.dayName(dayIndex);
    final dateText = ArabicDateFormatter.toDisplayDate(date);
    final suggestion = candidate.bestSuggestion;

    final buffer = StringBuffer()
      ..writeln('السلام عليكم ${candidate.teacher.formalName}، تحية طيبة.')
      ..writeln(
        'نرجو التنسيق لتغطية حصة ${originalTeacher.formalName} يوم $dayName الموافق $dateText، ${periodInfo.shortLabel} (${periodInfo.timeRange}) للصف $section (${originalTeacher.specialty}).',
      )
      ..writeln('نوع الإجراء: ${candidate.actionType.officialLabel}');

    if (suggestion != null) {
      buffer.writeln('اقتراح حصة التعويض: ${suggestion.whatsappSummary}.');
    }

    buffer.write(
      'شكراً لتعاونك — ${AppConstants.departmentName} (${AppConstants.schoolName}).',
    );
    return buffer.toString();
  }

  static String buildDirectoryMessage(Teacher teacher) {
    return 'السلام عليكم ${teacher.formalName}، تحية طيبة.\n'
        'التواصل بخصوص تنسيق الجدول / الحصص في ${AppConstants.departmentName} — ${AppConstants.schoolName}.';
  }

  static String buildRecordsSummaryForHead(List<SubstitutionRecord> records) {
    final pendingCount = records.where((r) => r.isPendingCompensation).length;
    final buffer = StringBuffer()
      ..writeln('📋 ملخص سجل التبديل والاحتياط — ${AppConstants.departmentName}')
      ..writeln('${AppConstants.schoolName} | ${AppConstants.departmentHead}')
      ..writeln(
        'الإجمالي: ${records.length} سجل | تعويضات معلقة: $pendingCount',
      )
      ..writeln('────────────────────');

    for (var i = 0; i < records.length; i++) {
      final r = records[i];
      buffer.writeln(
        '${i + 1}) ${r.dayName} (${r.formattedDate}) • ${r.periodInfo.compactLabel} (${r.section})',
      );
      buffer.writeln(
        '   الأصلية: ${r.originalTeacherName} ← البديلة: ${r.substituteTeacherName} (${r.substituteDepartmentName})',
      );
      buffer.writeln(
        '   الإجراء: ${r.statusBadgeLabel} | التعويض: ${r.compensationSummary} | السبب: ${r.reason}',
      );
    }

    return buffer.toString().trim();
  }

  /// Generates Excel-compatible UTF-8 CSV with BOM so Arabic renders properly
  /// on iOS Numbers, Excel Mobile, and Windows Excel.
  static String buildRecordsCsv(List<SubstitutionRecord> records) {
    final buffer = StringBuffer('\uFEFF')
      ..writeln(
        'التاريخ,اليوم,الحصة,الوقت,الصف,المادة,المعلمة الأصلية,المعلمة البديلة,قسم البديلة,نوع الإجراء,حالة التعويض,حصة التعويض,السبب',
      );

    for (final r in records) {
      final row = <String>[
        r.formattedDate,
        r.dayName,
        r.periodInfo.shortLabel,
        r.periodInfo.timeRange,
        r.section,
        r.subject,
        r.originalTeacherName,
        r.substituteTeacherName,
        r.substituteDepartmentName,
        r.actionType.officialLabel,
        r.statusBadgeLabel,
        r.compensationSummary,
        r.reason,
      ].map(_escapeCsv).join(',');
      buffer.writeln(row);
    }

    return buffer.toString();
  }

  static String _escapeCsv(String value) {
    final escaped = value.replaceAll('"', '""');
    return '"$escaped"';
  }
}
