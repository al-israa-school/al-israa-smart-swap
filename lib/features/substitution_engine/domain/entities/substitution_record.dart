import '../../../../core/constants/app_constants.dart';
import 'engine_models.dart';

/// Filter options in the Records & Compensations tab.
enum RecordFilter {
  all('الكل'),
  internalSwap('تبديل داخلي'),
  reserve('احتياط داخلي'),
  pending('تعويض خارجي معلق ⏳'),
  done('تم التعويض ✓');

  const RecordFilter(this.arabicLabel);
  final String arabicLabel;
}

/// Persistent substitution / reserve coverage record.
class SubstitutionRecord {
  const SubstitutionRecord({
    required this.id,
    required this.createdAtIso,
    required this.dateIso,
    required this.dayIndex,
    required this.period,
    required this.section,
    required this.subject,
    required this.originalTeacherId,
    required this.originalTeacherName,
    required this.substituteTeacherId,
    required this.substituteTeacherName,
    required this.substituteDepartmentName,
    required this.actionType,
    required this.compensationStatus,
    required this.reason,
    this.compensationSlot,
    this.manualCompensationNote,
  });

  final String id;
  final String createdAtIso;

  /// ISO date YYYY-MM-DD
  final String dateIso;
  final int dayIndex;
  final int period;
  final String section;
  final String subject;

  final String originalTeacherId;
  final String originalTeacherName;

  final String substituteTeacherId;
  final String substituteTeacherName;
  final String substituteDepartmentName;

  final SubstitutionActionType actionType;
  final CompensationStatus compensationStatus;
  final String reason;
  final CompensationSlot? compensationSlot;
  final String? manualCompensationNote;

  String get dayName => AppConstants.dayName(dayIndex);
  PeriodSlotInfo get periodInfo => AppConstants.periodInfo(period);

  bool get isPendingCompensation =>
      compensationStatus == CompensationStatus.pending;

  bool get isCompletedCompensation =>
      compensationStatus == CompensationStatus.completed;

  String get formattedDate {
    final parts = dateIso.split('-');
    if (parts.length == 3) {
      return '${parts[2]} / ${parts[1]} / ${parts[0]}';
    }
    return dateIso;
  }

  String get compensationSummary {
    if (compensationSlot != null) {
      return compensationSlot!.compactSummary;
    }
    if (manualCompensationNote != null &&
        manualCompensationNote!.trim().isNotEmpty) {
      return manualCompensationNote!.trim();
    }
    return 'حسب الاتفاق';
  }

  String get statusBadgeLabel {
    if (actionType == SubstitutionActionType.externalSwap) {
      return isCompletedCompensation
          ? 'تم التعويض ✓'
          : 'تبديل خارجي — تعويض معلق ⏳';
    }
    return actionType.officialLabel;
  }

  bool matchesFilter(RecordFilter filter) {
    switch (filter) {
      case RecordFilter.all:
        return true;
      case RecordFilter.internalSwap:
        return actionType == SubstitutionActionType.internalSwap;
      case RecordFilter.reserve:
        return actionType == SubstitutionActionType.internalReserve;
      case RecordFilter.pending:
        return isPendingCompensation;
      case RecordFilter.done:
        return isCompletedCompensation;
    }
  }

  SubstitutionRecord copyWith({
    CompensationStatus? compensationStatus,
    String? reason,
    CompensationSlot? compensationSlot,
    String? manualCompensationNote,
  }) {
    return SubstitutionRecord(
      id: id,
      createdAtIso: createdAtIso,
      dateIso: dateIso,
      dayIndex: dayIndex,
      period: period,
      section: section,
      subject: subject,
      originalTeacherId: originalTeacherId,
      originalTeacherName: originalTeacherName,
      substituteTeacherId: substituteTeacherId,
      substituteTeacherName: substituteTeacherName,
      substituteDepartmentName: substituteDepartmentName,
      actionType: actionType,
      compensationStatus: compensationStatus ?? this.compensationStatus,
      reason: reason ?? this.reason,
      compensationSlot: compensationSlot ?? this.compensationSlot,
      manualCompensationNote:
          manualCompensationNote ?? this.manualCompensationNote,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'createdAtIso': createdAtIso,
    'dateIso': dateIso,
    'dayIndex': dayIndex,
    'period': period,
    'section': section,
    'subject': subject,
    'originalTeacherId': originalTeacherId,
    'originalTeacherName': originalTeacherName,
    'substituteTeacherId': substituteTeacherId,
    'substituteTeacherName': substituteTeacherName,
    'substituteDepartmentName': substituteDepartmentName,
    'actionType': actionType.key,
    'compensationStatus': compensationStatus.key,
    'reason': reason,
    'compensationSlot': compensationSlot?.toJson(),
    'manualCompensationNote': manualCompensationNote,
  };

  factory SubstitutionRecord.fromJson(Map<String, dynamic> json) {
    final slotRaw = json['compensationSlot'];
    return SubstitutionRecord(
      id: json['id'] as String? ?? '',
      createdAtIso: json['createdAtIso'] as String? ?? '',
      dateIso: json['dateIso'] as String? ?? '',
      dayIndex: (json['dayIndex'] as num?)?.toInt() ?? 0,
      period: (json['period'] as num?)?.toInt() ?? 1,
      section: json['section'] as String? ?? '',
      subject: json['subject'] as String? ?? '',
      originalTeacherId: json['originalTeacherId'] as String? ?? '',
      originalTeacherName: json['originalTeacherName'] as String? ?? '',
      substituteTeacherId: json['substituteTeacherId'] as String? ?? '',
      substituteTeacherName: json['substituteTeacherName'] as String? ?? '',
      substituteDepartmentName:
          json['substituteDepartmentName'] as String? ?? '',
      actionType: SubstitutionActionType.fromKey(
        json['actionType'] as String? ?? '',
      ),
      compensationStatus: CompensationStatus.fromKey(
        json['compensationStatus'] as String? ?? '',
      ),
      reason: json['reason'] as String? ?? '',
      compensationSlot: slotRaw is Map<String, dynamic>
          ? CompensationSlot.fromJson(slotRaw)
          : null,
      manualCompensationNote: json['manualCompensationNote'] as String?,
    );
  }
}
