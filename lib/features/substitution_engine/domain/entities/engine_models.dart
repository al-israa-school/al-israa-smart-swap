import '../../../../core/constants/app_constants.dart';
import '../../../schedules/domain/entities/department.dart';
import '../../../schedules/domain/entities/teacher.dart';

/// Filtering strategy inside the Smart Substitution Engine.
enum EngineMode {
  smart('الكل (ذكي)'),
  swap('تبديل حصص'),
  reserve('احتياط');

  const EngineMode(this.arabicLabel);
  final String arabicLabel;
}

/// The 4-level coverage priority ladder.
enum PriorityTier {
  tier1(1),
  tier2(2),
  tier3(3),
  tier4(4);

  const PriorityTier(this.rank);
  final int rank;
}

/// Classification of the substitution action for official forms & reporting.
enum SubstitutionActionType {
  internalReserve(
    key: 'reserve',
    shortBadge: 'احتياط',
    officialLabel: 'احتياط داخلي (نفس الصف والتخصص)',
    requiresCompensation: false,
  ),
  internalSwap(
    key: 'internal-swap',
    shortBadge: 'داخلي',
    officialLabel: 'تبديل داخلي بالقسم',
    requiresCompensation: false,
  ),
  externalSwap(
    key: 'external-swap',
    shortBadge: 'تعويض ⏳',
    officialLabel: 'تبديل خارجي (يتطلب تعويض)',
    requiresCompensation: true,
  );

  const SubstitutionActionType({
    required this.key,
    required this.shortBadge,
    required this.officialLabel,
    required this.requiresCompensation,
  });

  final String key;
  final String shortBadge;
  final String officialLabel;
  final bool requiresCompensation;

  static SubstitutionActionType fromKey(String key) {
    for (final value in values) {
      if (value.key == key) return value;
    }
    return SubstitutionActionType.internalSwap;
  }
}

/// Compensation tracking lifecycle for external substitutions.
enum CompensationStatus {
  notRequired('none'),
  pending('pending'),
  completed('done');

  const CompensationStatus(this.key);
  final String key;

  static CompensationStatus fromKey(String key) {
    for (final value in values) {
      if (value.key == key) return value;
    }
    return CompensationStatus.notRequired;
  }
}

/// A mutual swap period where the substitute teaches a class (P1..P6)
/// and the original teacher is completely free.
class CompensationSlot {
  const CompensationSlot({
    required this.dayIndex,
    required this.period,
    required this.section,
    required this.isSameSection,
    required this.isSameGrade,
  });

  final int dayIndex;
  final int period;
  final String section;
  final bool isSameSection;
  final bool isSameGrade;

  String get dayName => AppConstants.dayName(dayIndex);
  PeriodSlotInfo get periodInfo => AppConstants.periodInfo(period);

  String get compactSummary => '$dayName ${periodInfo.compactLabel}';

  String get detailedLabel =>
      '$dayName — ${periodInfo.shortLabel} (${periodInfo.timeRange}) — صف $section';

  String get whatsappSummary =>
      '$dayName ${periodInfo.shortLabel} ($section)';

  Map<String, dynamic> toJson() => <String, dynamic>{
    'dayIndex': dayIndex,
    'period': period,
    'section': section,
    'isSameSection': isSameSection,
    'isSameGrade': isSameGrade,
  };

  factory CompensationSlot.fromJson(Map<String, dynamic> json) {
    return CompensationSlot(
      dayIndex: (json['dayIndex'] as num).toInt(),
      period: (json['period'] as num).toInt(),
      section: json['section'] as String? ?? '',
      isSameSection: json['isSameSection'] as bool? ?? false,
      isSameGrade: json['isSameGrade'] as bool? ?? false,
    );
  }
}

/// Ranked candidate teacher returned by the Smart Substitution Engine.
class SubstituteCandidate {
  const SubstituteCandidate({
    required this.teacher,
    required this.department,
    required this.tier,
    required this.actionType,
    required this.dailyLoad,
    required this.fairnessCoverageCount,
    required this.teachesSameSection,
    required this.teachesSameGrade,
    required this.suggestions,
  });

  final Teacher teacher;
  final Department department;
  final PriorityTier tier;
  final SubstitutionActionType actionType;
  final int dailyLoad;
  final int fairnessCoverageCount;
  final bool teachesSameSection;
  final bool teachesSameGrade;
  final List<CompensationSlot> suggestions;

  CompensationSlot? get bestSuggestion =>
      suggestions.isEmpty ? null : suggestions.first;

  bool get hasSameSectionSwap =>
      suggestions.isNotEmpty && suggestions.first.isSameSection;
}

/// Metadata & candidates for one tier group in the engine result.
class TierGroup {
  const TierGroup({
    required this.tier,
    required this.title,
    required this.filterChipLabel,
    required this.candidates,
  });

  final PriorityTier tier;
  final String title;
  final String filterChipLabel;
  final List<SubstituteCandidate> candidates;
}

/// Complete output of a single engine evaluation.
class EngineEvaluation {
  const EngineEvaluation({
    required this.originalTeacher,
    required this.dayIndex,
    required this.period,
    required this.targetSection,
    required this.mode,
    required this.isExcludedPeriod,
    required this.hasClassAtPeriod,
    required this.groups,
  });

  final Teacher originalTeacher;
  final int dayIndex;
  final int period;
  final String targetSection;
  final EngineMode mode;
  final bool isExcludedPeriod;
  final bool hasClassAtPeriod;
  final List<TierGroup> groups;

  int get totalCandidates =>
      groups.fold<int>(0, (sum, g) => sum + g.candidates.length);

  bool get canSubstitute => !isExcludedPeriod && hasClassAtPeriod;

  List<TierGroup> groupsForFilter(PriorityTier? selectedTier) {
    if (selectedTier == null) return groups;
    return groups.where((g) => g.tier == selectedTier).toList(growable: false);
  }
}
