import '../../../../core/constants/app_constants.dart';

/// Represents a single concrete teaching period in a teacher's weekly timetable.
class TeachingSlot {
  const TeachingSlot({
    required this.dayIndex,
    required this.period,
    required this.section,
  });

  /// 0 = Sunday .. 4 = Thursday
  final int dayIndex;

  /// 1..7
  final int period;

  /// Section label e.g. "1/12ع" or "4/10"
  final String section;

  String get dayName => AppConstants.dayName(dayIndex);
  PeriodSlotInfo get periodInfo => AppConstants.periodInfo(period);
  String get grade => Teacher.extractGrade(section);
}

/// Immutable teacher entity with precomputed O(1) lookup structures for
/// instant substitution matching and zero build-time scanning overhead.
class Teacher {
  Teacher({
    required this.id,
    required this.name,
    required this.departmentId,
    required this.specialty,
    required this.schedule,
    this.phone,
    this.isDepartmentHead = false,
  }) : _computed = _PrecomputedTeacherIndex.build(schedule);

  final String id;
  final String name;
  final String departmentId;
  final String specialty;
  final String? phone;
  final bool isDepartmentHead;

  /// 5 days (Sun..Thu) × 7 periods (P1..P7). Empty string means free.
  final List<List<String>> schedule;

  final _PrecomputedTeacherIndex _computed;

  /// Prefixed formal Arabic display name ("أ. شيماء عاطف").
  String get formalName => name.startsWith('أ.') ? name : 'أ. $name';

  bool get isChemPhys => departmentId == AppConstants.chemPhysDeptId;
  bool get isBioGeo => departmentId == AppConstants.bioGeoDeptId;
  bool get isPhysics =>
      isChemPhys && specialty == AppConstants.physicsSpecialty;
  bool get isChemistry =>
      isChemPhys && specialty == AppConstants.chemistrySpecialty;

  String get specialtyIcon {
    if (isPhysics) return '⚛️';
    if (isChemistry) return '🧪';
    return '🏫';
  }

  /// Total teaching periods across the week (excluding meetings & free slots).
  int get weeklyLoad => _computed.weeklyLoad;

  /// Sorted unique sections taught by this teacher.
  List<String> get assignedSections => _computed.sortedSections;

  /// Precomputed non-meeting teaching slots within Periods 1..6 for fast swaps.
  List<TeachingSlot> get eligibleSwapSlots => _computed.eligibleSwapSlots;

  /// Returns raw cell text at [dayIndex] (0..4) and [period] (1..7).
  String slotAt(int dayIndex, int period) {
    if (dayIndex < 0 ||
        dayIndex >= schedule.length ||
        period < 1 ||
        period > AppConstants.totalPeriods) {
      return '';
    }
    final row = schedule[dayIndex];
    if (period - 1 >= row.length) return '';
    return row[period - 1];
  }

  /// True if the teacher has NO class and NO department meeting at the slot.
  bool isFreeAt(int dayIndex, int period) => slotAt(dayIndex, period).isEmpty;

  /// True if the teacher has a department meeting at the slot.
  bool hasMeetingAt(int dayIndex, int period) =>
      slotAt(dayIndex, period).contains(AppConstants.meetingMarker);

  /// True if the teacher teaches an actual class (not free and not a meeting).
  bool hasClassAt(int dayIndex, int period) {
    final cell = slotAt(dayIndex, period);
    return cell.isNotEmpty && !cell.contains(AppConstants.meetingMarker);
  }

  /// O(1) daily teaching load for [dayIndex].
  int dailyLoad(int dayIndex) {
    if (dayIndex < 0 || dayIndex >= _computed.dailyLoads.length) return 0;
    return _computed.dailyLoads[dayIndex];
  }

  /// O(1) check whether teacher teaches exact [section] (e.g., "1/12ع").
  bool teachesSection(String section) => _computed.sectionSet.contains(section);

  /// O(1) check whether teacher teaches the same grade (e.g., "12" from "1/12ع").
  bool teachesGrade(String grade) =>
      grade.isNotEmpty && _computed.gradeSet.contains(grade);

  static final RegExp _gradeRegex = RegExp(r'/(\d+)');

  /// Extracts normalized grade number (e.g., "1/12ع" -> "12", "4/10" -> "10").
  static String extractGrade(String section) {
    final match = _gradeRegex.firstMatch(section);
    return match?.group(1) ?? '';
  }
}

class _PrecomputedTeacherIndex {
  const _PrecomputedTeacherIndex({
    required this.dailyLoads,
    required this.weeklyLoad,
    required this.sectionSet,
    required this.gradeSet,
    required this.sortedSections,
    required this.eligibleSwapSlots,
  });

  final List<int> dailyLoads;
  final int weeklyLoad;
  final Set<String> sectionSet;
  final Set<String> gradeSet;
  final List<String> sortedSections;
  final List<TeachingSlot> eligibleSwapSlots;

  factory _PrecomputedTeacherIndex.build(List<List<String>> schedule) {
    final dailyLoads = List<int>.filled(AppConstants.schoolDays.length, 0);
    var weeklyLoad = 0;
    final sectionSet = <String>{};
    final gradeSet = <String>{};
    final eligibleSwapSlots = <TeachingSlot>[];

    for (var d = 0; d < schedule.length && d < dailyLoads.length; d++) {
      final row = schedule[d];
      var dayCount = 0;
      for (var pIdx = 0; pIdx < row.length; pIdx++) {
        final cell = row[pIdx].trim();
        if (cell.isEmpty || cell.contains(AppConstants.meetingMarker)) {
          continue;
        }
        dayCount++;
        weeklyLoad++;
        sectionSet.add(cell);
        final grade = Teacher.extractGrade(cell);
        if (grade.isNotEmpty) {
          gradeSet.add(grade);
        }
        final periodNumber = pIdx + 1;
        if (periodNumber <= AppConstants.maxEligiblePeriod) {
          eligibleSwapSlots.add(
            TeachingSlot(dayIndex: d, period: periodNumber, section: cell),
          );
        }
      }
      dailyLoads[d] = dayCount;
    }

    final sortedSections = sectionSet.toList()..sort();
    return _PrecomputedTeacherIndex(
      dailyLoads: List<int>.unmodifiable(dailyLoads),
      weeklyLoad: weeklyLoad,
      sectionSet: Set<String>.unmodifiable(sectionSet),
      gradeSet: Set<String>.unmodifiable(gradeSet),
      sortedSections: List<String>.unmodifiable(sortedSections),
      eligibleSwapSlots: List<TeachingSlot>.unmodifiable(eligibleSwapSlots),
    );
  }
}
