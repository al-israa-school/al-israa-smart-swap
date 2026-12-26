import '../../../../core/constants/app_constants.dart';
import '../../../schedules/domain/entities/school_dataset.dart';
import '../../../schedules/domain/entities/teacher.dart';
import '../entities/engine_models.dart';

/// Pure, stateless, sub-millisecond substitution & reserve allocation engine.
///
/// Enforces Al-Israa Chemistry & Physics department rules:
/// 1. Period 7 is automatically excluded for coverage and compensation.
/// 2. Teachers with department meetings (`اجتماع`) are strictly excluded.
/// 3. Four-tier priority ladder: same specialty -> partner specialty within
///    Chem/Phys -> Biology & Geology -> all remaining school departments.
/// 4. Smart mutual compensation finder matching P1..P6 free slots with
///    same-section priority.
class SmartSubstitutionEngine {
  const SmartSubstitutionEngine();

  /// Evaluates and ranks all eligible substitute teachers for the requested slot.
  EngineEvaluation evaluate({
    required SchoolDataset dataset,
    required Teacher originalTeacher,
    required int dayIndex,
    required int period,
    required EngineMode mode,
    Map<String, int> coverageFairnessCounts = const <String, int>{},
  }) {
    final isExcluded = period >= AppConstants.excludedPeriodNumber;
    final targetSection = originalTeacher.slotAt(dayIndex, period);
    final hasClass = originalTeacher.hasClassAt(dayIndex, period);

    if (isExcluded || !hasClass) {
      return EngineEvaluation(
        originalTeacher: originalTeacher,
        dayIndex: dayIndex,
        period: period,
        targetSection: targetSection,
        mode: mode,
        isExcludedPeriod: isExcluded,
        hasClassAtPeriod: hasClass,
        groups: const <TierGroup>[],
      );
    }

    final targetGrade = Teacher.extractGrade(targetSection);
    final originalIsChemistry = originalTeacher.isChemistry;

    final tierBuckets = <PriorityTier, List<SubstituteCandidate>>{
      PriorityTier.tier1: <SubstituteCandidate>[],
      PriorityTier.tier2: <SubstituteCandidate>[],
      PriorityTier.tier3: <SubstituteCandidate>[],
      PriorityTier.tier4: <SubstituteCandidate>[],
    };

    for (final candidate in dataset.teachers) {
      if (candidate.id == originalTeacher.id) continue;
      if (!candidate.isFreeAt(dayIndex, period)) continue;

      final dept = dataset.departmentOf(candidate);
      if (dept == null) continue;

      final tier = _resolveTier(
        candidate: candidate,
        originalIsChemistry: originalIsChemistry,
      );

      final sameSection = candidate.teachesSection(targetSection);
      final sameGrade = candidate.teachesGrade(targetGrade);
      final actionType = _resolveActionType(
        original: originalTeacher,
        candidate: candidate,
        sameSection: sameSection,
        sameGrade: sameGrade,
      );

      final suggestions = _findCompensationSlots(
        original: originalTeacher,
        candidate: candidate,
        originalDayIndex: dayIndex,
        originalPeriod: period,
        targetSection: targetSection,
        targetGrade: targetGrade,
      );

      if (!_passesModeFilter(
        mode: mode,
        actionType: actionType,
        hasSwapSuggestion: suggestions.isNotEmpty,
        isInternalDept: candidate.isChemPhys,
      )) {
        continue;
      }

      tierBuckets[tier]!.add(
        SubstituteCandidate(
          teacher: candidate,
          department: dept,
          tier: tier,
          actionType: actionType,
          dailyLoad: candidate.dailyLoad(dayIndex),
          fairnessCoverageCount: coverageFairnessCounts[candidate.id] ?? 0,
          teachesSameSection: sameSection,
          teachesSameGrade: sameGrade,
          suggestions: suggestions,
        ),
      );
    }

    for (final list in tierBuckets.values) {
      list.sort(_compareCandidates);
    }

    final groups = <TierGroup>[
      TierGroup(
        tier: PriorityTier.tier1,
        title: originalIsChemistry
            ? 'الأولوية 1: معلمات الكيمياء (تبديل / احتياط داخلي بينهن وبين بعض)'
            : 'الأولوية 1: معلمات الفيزياء (تبديل / احتياط داخلي بينهن وبين بعض)',
        filterChipLabel: originalIsChemistry ? '1) الكيمياء 🧪' : '1) الفيزياء ⚛️',
        candidates: List<SubstituteCandidate>.unmodifiable(
          tierBuckets[PriorityTier.tier1]!,
        ),
      ),
      TierGroup(
        tier: PriorityTier.tier2,
        title: originalIsChemistry
            ? 'الأولوية 2: معلمات الفيزياء (داخلي ضمن القسم)'
            : 'الأولوية 2: معلمات الكيمياء (داخلي ضمن القسم)',
        filterChipLabel: originalIsChemistry ? '2) الفيزياء ⚛️' : '2) الكيمياء 🧪',
        candidates: List<SubstituteCandidate>.unmodifiable(
          tierBuckets[PriorityTier.tier2]!,
        ),
      ),
      TierGroup(
        tier: PriorityTier.tier3,
        title:
            'الأولوية 3: قسم الأحياء والجيولوجيا (تبديل خارجي مع تعويض الحصة)',
        filterChipLabel: '3) الأحياء والجيولوجيا 🧬',
        candidates: List<SubstituteCandidate>.unmodifiable(
          tierBuckets[PriorityTier.tier3]!,
        ),
      ),
      TierGroup(
        tier: PriorityTier.tier4,
        title: 'الأولوية 4: بقية أقسام المدرسة (تضمين كامل خارج القسمين)',
        filterChipLabel: '4) بقية المدرسة 🏫',
        candidates: List<SubstituteCandidate>.unmodifiable(
          tierBuckets[PriorityTier.tier4]!,
        ),
      ),
    ];

    return EngineEvaluation(
      originalTeacher: originalTeacher,
      dayIndex: dayIndex,
      period: period,
      targetSection: targetSection,
      mode: mode,
      isExcludedPeriod: false,
      hasClassAtPeriod: true,
      groups: List<TierGroup>.unmodifiable(groups),
    );
  }

  /// Picks the first eligible class period (P1..P6) for [teacher] on [dayIndex],
  /// returning `null` if the teacher has no classes that day.
  int? firstEligiblePeriodFor(Teacher teacher, int dayIndex) {
    for (var p = 1; p <= AppConstants.maxEligiblePeriod; p++) {
      if (teacher.hasClassAt(dayIndex, p)) return p;
    }
    return null;
  }

  PriorityTier _resolveTier({
    required Teacher candidate,
    required bool originalIsChemistry,
  }) {
    if (candidate.isChemPhys) {
      if (originalIsChemistry) {
        return candidate.isChemistry ? PriorityTier.tier1 : PriorityTier.tier2;
      }
      return candidate.isPhysics ? PriorityTier.tier1 : PriorityTier.tier2;
    }
    if (candidate.isBioGeo) {
      return PriorityTier.tier3;
    }
    return PriorityTier.tier4;
  }

  SubstitutionActionType _resolveActionType({
    required Teacher original,
    required Teacher candidate,
    required bool sameSection,
    required bool sameGrade,
  }) {
    if (candidate.isChemPhys) {
      final sameSpecialty = candidate.specialty == original.specialty;
      if (sameSpecialty && (sameSection || sameGrade)) {
        return SubstitutionActionType.internalReserve;
      }
      return SubstitutionActionType.internalSwap;
    }
    return SubstitutionActionType.externalSwap;
  }

  bool _passesModeFilter({
    required EngineMode mode,
    required SubstitutionActionType actionType,
    required bool hasSwapSuggestion,
    required bool isInternalDept,
  }) {
    switch (mode) {
      case EngineMode.smart:
        return true;
      case EngineMode.swap:
        return hasSwapSuggestion;
      case EngineMode.reserve:
        return isInternalDept ||
            actionType == SubstitutionActionType.internalReserve;
    }
  }

  List<CompensationSlot> _findCompensationSlots({
    required Teacher original,
    required Teacher candidate,
    required int originalDayIndex,
    required int originalPeriod,
    required String targetSection,
    required String targetGrade,
  }) {
    final results = <CompensationSlot>[];
    for (final slot in candidate.eligibleSwapSlots) {
      if (slot.dayIndex == originalDayIndex && slot.period == originalPeriod) {
        continue;
      }
      if (!original.isFreeAt(slot.dayIndex, slot.period)) continue;

      final isSameSection = slot.section == targetSection;
      final isSameGrade =
          targetGrade.isNotEmpty && slot.grade == targetGrade;

      results.add(
        CompensationSlot(
          dayIndex: slot.dayIndex,
          period: slot.period,
          section: slot.section,
          isSameSection: isSameSection,
          isSameGrade: isSameGrade,
        ),
      );
    }

    results.sort((a, b) {
      if (a.isSameSection != b.isSameSection) {
        return a.isSameSection ? -1 : 1;
      }
      final dayCmp = a.dayIndex.compareTo(b.dayIndex);
      if (dayCmp != 0) return dayCmp;
      return a.period.compareTo(b.period);
    });

    return List<CompensationSlot>.unmodifiable(results);
  }

  int _compareCandidates(SubstituteCandidate a, SubstituteCandidate b) {
    // 1. Teaches exact same section first
    if (a.teachesSameSection != b.teachesSameSection) {
      return a.teachesSameSection ? -1 : 1;
    }
    // 2. Has a same-section mutual swap suggestion
    if (a.hasSameSectionSwap != b.hasSameSectionSwap) {
      return a.hasSameSectionSwap ? -1 : 1;
    }
    // 3. Teaches same grade level
    if (a.teachesSameGrade != b.teachesSameGrade) {
      return a.teachesSameGrade ? -1 : 1;
    }
    // 4. Lighter daily load on that day (fairness)
    final dailyCmp = a.dailyLoad.compareTo(b.dailyLoad);
    if (dailyCmp != 0) return dailyCmp;
    // 5. Fewer historical coverages logged (cumulative fairness)
    final fairnessCmp = a.fairnessCoverageCount.compareTo(
      b.fairnessCoverageCount,
    );
    if (fairnessCmp != 0) return fairnessCmp;
    // 6. Has at least one mutual swap suggestion
    final aHasSwap = a.suggestions.isNotEmpty;
    final bHasSwap = b.suggestions.isNotEmpty;
    if (aHasSwap != bHasSwap) {
      return aHasSwap ? -1 : 1;
    }
    // 7. Lighter weekly load overall
    final weeklyCmp = a.teacher.weeklyLoad.compareTo(b.teacher.weeklyLoad);
    if (weeklyCmp != 0) return weeklyCmp;
    return a.teacher.name.compareTo(b.teacher.name);
  }
}
