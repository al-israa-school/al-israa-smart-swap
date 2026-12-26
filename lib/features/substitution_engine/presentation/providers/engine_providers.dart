import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/arabic_date_formatter.dart';
import '../../../schedules/domain/entities/school_dataset.dart';
import '../../../schedules/presentation/providers/schedule_providers.dart';
import '../../data/repositories/local_substitution_repository.dart';
import '../../domain/entities/engine_models.dart';
import '../../domain/entities/substitution_record.dart';
import '../../domain/repositories/substitution_repository.dart';
import '../../domain/services/smart_substitution_engine.dart';

/// Active bottom-navigation / shell tab index (0..5).
final activeTabIndexProvider = StateProvider<int>((ref) => 0);

/// Selected day for Dashboard "Today's Quick View" (0 = Sun .. 4 = Thu).
final dashboardDayIndexProvider = StateProvider<int>((ref) => 0);

/// Selected specialty filter in the Directory tab: 'all', 'فيزياء', or 'كيمياء'.
final directoryFilterProvider = StateProvider<String>((ref) => 'all');

/// Selected filter pill in Records tab.
final recordFilterProvider = StateProvider<RecordFilter>(
  (ref) => RecordFilter.all,
);

/// Currently selected record for the Official Dual A4 Form (`null` = blank form).
final selectedPrintRecordProvider = StateProvider<SubstitutionRecord?>(
  (ref) => null,
);

/// Toggle between Dual Copy (2-per-A4) and Single Copy preview in Print tab.
final dualCopyPreviewProvider = StateProvider<bool>((ref) => true);

/// Overridden at startup in `main.dart` for synchronous 0ms boot.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'sharedPreferencesProvider must be overridden at app startup',
  );
});

final substitutionRepositoryProvider = Provider<SubstitutionRepository>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return LocalSubstitutionRepository(prefs);
});

final smartSubstitutionEngineProvider = Provider<SmartSubstitutionEngine>((
  ref,
) {
  return const SmartSubstitutionEngine();
});

/// Preloaded initial records overridden at startup so UI has zero flicker.
final initialRecordsProvider = Provider<List<SubstitutionRecord>>(
  (ref) => const <SubstitutionRecord>[],
);

/// Persistent state manager for confirmed substitutions & compensation tracking.
class RecordsNotifier extends StateNotifier<List<SubstitutionRecord>> {
  RecordsNotifier(this._repository, List<SubstitutionRecord> initial)
    : super(initial);

  final SubstitutionRepository _repository;

  Future<void> addRecord(SubstitutionRecord record) async {
    final updated = List<SubstitutionRecord>.unmodifiable(<SubstitutionRecord>[
      record,
      ...state,
    ]);
    state = updated;
    await _repository.saveAll(updated);
  }

  Future<void> toggleCompensationStatus(String recordId) async {
    final updated = state
        .map((record) {
          if (record.id != recordId) return record;
          if (record.actionType != SubstitutionActionType.externalSwap) {
            return record;
          }
          final nextStatus = record.isCompletedCompensation
              ? CompensationStatus.pending
              : CompensationStatus.completed;
          return record.copyWith(compensationStatus: nextStatus);
        })
        .toList(growable: false);
    state = List<SubstitutionRecord>.unmodifiable(updated);
    await _repository.saveAll(state);
  }

  Future<void> deleteRecord(String recordId) async {
    final updated = state
        .where((r) => r.id != recordId)
        .toList(growable: false);
    state = List<SubstitutionRecord>.unmodifiable(updated);
    await _repository.saveAll(state);
  }

  Future<void> clearAll() async {
    state = const <SubstitutionRecord>[];
    await _repository.clear();
  }

  Future<void> seedDemoRecords(SchoolDataset dataset) async {
    final now = ArabicDateFormatter.nextSchoolDate(DateTime.now());
    final sunDate = ArabicDateFormatter.toIsoDate(
      ArabicDateFormatter.dateForSchoolDay(now, 0),
    );
    final monDate = ArabicDateFormatter.toIsoDate(
      ArabicDateFormatter.dateForSchoolDay(now, 1),
    );
    final tueDate = ArabicDateFormatter.toIsoDate(
      ArabicDateFormatter.dateForSchoolDay(now, 2),
    );

    final samples = <SubstitutionRecord>[
      SubstitutionRecord(
        id: 'demo_1',
        createdAtIso: DateTime.now().toIso8601String(),
        dateIso: sunDate,
        dayIndex: 0,
        period: 3,
        section: '1/12ع',
        subject: 'فيزياء',
        originalTeacherId: 't_shaimaa',
        originalTeacherName: 'أ. شيماء عاطف',
        substituteTeacherId: 't_nashwa',
        substituteTeacherName: 'أ. نشوى إبراهيم',
        substituteDepartmentName: 'الكيمياء والفيزياء',
        actionType: SubstitutionActionType.internalReserve,
        compensationStatus: CompensationStatus.notRequired,
        reason: 'استئذان رسمي',
        compensationSlot: const CompensationSlot(
          dayIndex: 0,
          period: 1,
          section: '4/10',
          isSameSection: false,
          isSameGrade: false,
        ),
      ),
      SubstitutionRecord(
        id: 'demo_2',
        createdAtIso: DateTime.now().toIso8601String(),
        dateIso: monDate,
        dayIndex: 1,
        period: 4,
        section: '1/12ع',
        subject: 'كيمياء',
        originalTeacherId: 't_rasha',
        originalTeacherName: 'أ. رشا عوني',
        substituteTeacherId: 't_ghada',
        substituteTeacherName: 'أ. غاده على',
        substituteDepartmentName: 'الكيمياء والفيزياء',
        actionType: SubstitutionActionType.internalSwap,
        compensationStatus: CompensationStatus.notRequired,
        reason: 'تبديل متفق عليه',
        compensationSlot: const CompensationSlot(
          dayIndex: 1,
          period: 1,
          section: '4/10',
          isSameSection: false,
          isSameGrade: false,
        ),
      ),
      SubstitutionRecord(
        id: 'demo_3',
        createdAtIso: DateTime.now().toIso8601String(),
        dateIso: tueDate,
        dayIndex: 2,
        period: 3,
        section: '4/12ع',
        subject: 'فيزياء',
        originalTeacherId: 't_nashwa',
        originalTeacherName: 'أ. نشوى إبراهيم',
        substituteTeacherId: 'bio_geo_3',
        substituteTeacherName: 'أ. أنفال (أحياء)',
        substituteDepartmentName: 'الأحياء والجيولوجيا',
        actionType: SubstitutionActionType.externalSwap,
        compensationStatus: CompensationStatus.pending,
        reason: 'حضور ورشة / اجتماع',
        compensationSlot: const CompensationSlot(
          dayIndex: 2,
          period: 1,
          section: '3/12ع',
          isSameSection: false,
          isSameGrade: true,
        ),
      ),
      SubstitutionRecord(
        id: 'demo_4',
        createdAtIso: DateTime.now().toIso8601String(),
        dateIso: sunDate,
        dayIndex: 0,
        period: 1,
        section: '1/11ع',
        subject: 'كيمياء',
        originalTeacherId: 't_manal',
        originalTeacherName: 'أ. منال صلاح',
        substituteTeacherId: 'bio_geo_7',
        substituteTeacherName: 'أ. نوف (جيولوجيا)',
        substituteDepartmentName: 'الأحياء والجيولوجيا',
        actionType: SubstitutionActionType.externalSwap,
        compensationStatus: CompensationStatus.completed,
        reason: 'مهمة مدرسية',
        compensationSlot: const CompensationSlot(
          dayIndex: 0,
          period: 6,
          section: '1/11ع',
          isSameSection: true,
          isSameGrade: true,
        ),
      ),
    ];

    final existingIds = state.map((e) => e.id).toSet();
    final toPrepend = samples
        .where((s) => !existingIds.contains(s.id))
        .toList(growable: false);
    if (toPrepend.isEmpty) return;

    final updated = List<SubstitutionRecord>.unmodifiable(<SubstitutionRecord>[
      ...toPrepend,
      ...state,
    ]);
    state = updated;
    await _repository.saveAll(updated);
  }
}

final recordsProvider =
    StateNotifierProvider<RecordsNotifier, List<SubstitutionRecord>>((ref) {
      final repo = ref.watch(substitutionRepositoryProvider);
      final initial = ref.watch(initialRecordsProvider);
      return RecordsNotifier(repo, initial);
    });

/// Derived map of how many times each teacher has covered a period (O(R)).
final fairnessCountsProvider = Provider<Map<String, int>>((ref) {
  final records = ref.watch(recordsProvider);
  final counts = <String, int>{};
  for (final record in records) {
    counts[record.substituteTeacherId] =
        (counts[record.substituteTeacherId] ?? 0) + 1;
  }
  return Map<String, int>.unmodifiable(counts);
});

/// Pending external compensation count for KPI & badges.
final pendingCompensationsCountProvider = Provider<int>((ref) {
  final records = ref.watch(recordsProvider);
  return records.where((r) => r.isPendingCompensation).length;
});

/// Immutable selection state for the Smart Substitution Engine tab.
class EngineSelectionState {
  const EngineSelectionState({
    required this.dayIndex,
    required this.date,
    required this.teacherId,
    required this.period,
    required this.reason,
    required this.mode,
    this.selectedTier,
  });

  final int dayIndex;
  final DateTime date;
  final String teacherId;
  final int period;
  final String reason;
  final EngineMode mode;
  final PriorityTier? selectedTier;

  EngineSelectionState copyWith({
    int? dayIndex,
    DateTime? date,
    String? teacherId,
    int? period,
    String? reason,
    EngineMode? mode,
    PriorityTier? selectedTier,
    bool clearSelectedTier = false,
  }) {
    return EngineSelectionState(
      dayIndex: dayIndex ?? this.dayIndex,
      date: date ?? this.date,
      teacherId: teacherId ?? this.teacherId,
      period: period ?? this.period,
      reason: reason ?? this.reason,
      mode: mode ?? this.mode,
      selectedTier: clearSelectedTier
          ? null
          : (selectedTier ?? this.selectedTier),
    );
  }
}

class EngineSelectionNotifier extends StateNotifier<EngineSelectionState> {
  EngineSelectionNotifier(this._dataset, this._engine)
    : super(_createDefaultState(_dataset, _engine));

  final SchoolDataset _dataset;
  final SmartSubstitutionEngine _engine;

  static EngineSelectionState _createDefaultState(
    SchoolDataset dataset,
    SmartSubstitutionEngine engine,
  ) {
    final defaultDate = ArabicDateFormatter.dateForSchoolDay(
      DateTime.now(),
      0,
    );
    final defaultTeacher = dataset.teacherById['t_shaimaa'] ??
        dataset.chemPhysTeachers.first;
    final defaultPeriod = engine.firstEligiblePeriodFor(defaultTeacher, 0) ?? 3;
    return EngineSelectionState(
      dayIndex: 0,
      date: defaultDate,
      teacherId: defaultTeacher.id,
      period: defaultPeriod,
      reason: AppConstants.substitutionReasons.first,
      mode: EngineMode.smart,
    );
  }

  void setMode(EngineMode mode) {
    state = state.copyWith(mode: mode);
  }

  void setDay(int dayIndex) {
    final teacher = _dataset.teacherById[state.teacherId];
    final nextDate = ArabicDateFormatter.dateForSchoolDay(state.date, dayIndex);
    final nextPeriod = teacher == null
        ? state.period
        : (_engine.firstEligiblePeriodFor(teacher, dayIndex) ?? state.period);
    state = state.copyWith(
      dayIndex: dayIndex,
      date: nextDate,
      period: nextPeriod,
    );
  }

  void setDate(DateTime date) {
    final normalized = ArabicDateFormatter.nextSchoolDate(date);
    final dayIdx = ArabicDateFormatter.schoolDayIndexFromDate(normalized);
    final teacher = _dataset.teacherById[state.teacherId];
    final nextPeriod = teacher == null
        ? state.period
        : (_engine.firstEligiblePeriodFor(teacher, dayIdx) ?? state.period);
    state = state.copyWith(
      date: normalized,
      dayIndex: dayIdx,
      period: nextPeriod,
    );
  }

  void setTeacher(String teacherId) {
    final teacher = _dataset.teacherById[teacherId];
    if (teacher == null) return;
    var nextDay = state.dayIndex;
    var nextPeriod = _engine.firstEligiblePeriodFor(teacher, nextDay);
    if (nextPeriod == null) {
      // Auto-pick first day of the week where this teacher has a class
      for (var d = 0; d < AppConstants.schoolDays.length; d++) {
        final found = _engine.firstEligiblePeriodFor(teacher, d);
        if (found != null) {
          nextDay = d;
          nextPeriod = found;
          break;
        }
      }
    }
    state = state.copyWith(
      teacherId: teacherId,
      dayIndex: nextDay,
      date: ArabicDateFormatter.dateForSchoolDay(state.date, nextDay),
      period: nextPeriod ?? 1,
      clearSelectedTier: true,
    );
  }

  void setPeriod(int period) {
    if (period >= AppConstants.excludedPeriodNumber) return;
    state = state.copyWith(period: period);
  }

  void setReason(String reason) {
    state = state.copyWith(reason: reason);
  }

  void setTierFilter(PriorityTier? tier) {
    state = state.copyWith(
      selectedTier: tier,
      clearSelectedTier: tier == null,
    );
  }

  /// Directly jumps from Dashboard table or Directory card to a specific slot.
  void jumpToSlot({
    required String teacherId,
    required int dayIndex,
    int? period,
  }) {
    final teacher = _dataset.teacherById[teacherId];
    if (teacher == null) return;
    final resolvedPeriod =
        period ?? _engine.firstEligiblePeriodFor(teacher, dayIndex) ?? 1;
    state = state.copyWith(
      teacherId: teacherId,
      dayIndex: dayIndex,
      date: ArabicDateFormatter.dateForSchoolDay(state.date, dayIndex),
      period: resolvedPeriod,
      mode: EngineMode.smart,
      clearSelectedTier: true,
    );
  }

  /// Loads the signature live demo scenario (أ. شيماء عاطف — الأحد — الحصة 3 — 1/12ع).
  void loadDemoScenario() {
    jumpToSlot(teacherId: 't_shaimaa', dayIndex: 0, period: 3);
    state = state.copyWith(reason: AppConstants.substitutionReasons.first);
  }
}

final engineSelectionProvider =
    StateNotifierProvider<EngineSelectionNotifier, EngineSelectionState>((ref) {
      final dataset = ref.watch(schoolDatasetProvider);
      final engine = ref.watch(smartSubstitutionEngineProvider);
      return EngineSelectionNotifier(dataset, engine);
    });

/// Memoized engine evaluation provider.
/// Notice: changing `selectedTier` does NOT invalidate this provider!
final engineEvaluationProvider = Provider<EngineEvaluation>((ref) {
  final dataset = ref.watch(schoolDatasetProvider);
  final engine = ref.watch(smartSubstitutionEngineProvider);
  final fairnessCounts = ref.watch(fairnessCountsProvider);

  final teacherId = ref.watch(
    engineSelectionProvider.select((s) => s.teacherId),
  );
  final dayIndex = ref.watch(engineSelectionProvider.select((s) => s.dayIndex));
  final period = ref.watch(engineSelectionProvider.select((s) => s.period));
  final mode = ref.watch(engineSelectionProvider.select((s) => s.mode));

  final teacher =
      dataset.teacherById[teacherId] ?? dataset.chemPhysTeachers.first;

  return engine.evaluate(
    dataset: dataset,
    originalTeacher: teacher,
    dayIndex: dayIndex,
    period: period,
    mode: mode,
    coverageFairnessCounts: fairnessCounts,
  );
});
