import 'dart:convert';
import 'dart:io';

import 'package:al_israa_smart_swap/core/constants/app_constants.dart';
import 'package:al_israa_smart_swap/features/schedules/data/models/schedule_dto.dart';
import 'package:al_israa_smart_swap/features/schedules/domain/entities/school_dataset.dart';
import 'package:al_israa_smart_swap/features/substitution_engine/domain/entities/engine_models.dart';
import 'package:al_israa_smart_swap/features/substitution_engine/domain/services/smart_substitution_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late SchoolDataset dataset;
  const engine = SmartSubstitutionEngine();

  setUpAll(() {
    final jsonText = File(
      'assets/data/school_schedules.json',
    ).readAsStringSync();
    final decoded = jsonDecode(jsonText) as Map<String, Object?>;
    dataset = ScheduleDatasetParser.parse(decoded);
  });

  group('Official School Dataset Integrity', () {
    test('contains all 14 departments, 97 teachers, and 84 Chem/Phys periods', () {
      expect(dataset.departments.length, 14);
      expect(dataset.teachers.length, 97);
      expect(dataset.chemPhysTeachers.length, 10);
      expect(dataset.physicsCount, 5);
      expect(dataset.chemistryCount, 5);
      expect(dataset.physicsWeeklyLoad, 42);
      expect(dataset.chemistryWeeklyLoad, 42);
      expect(dataset.chemPhysWeeklyLoad, 84);
    });

    test('Chem/Phys department has zero 7th-period classes', () {
      for (final teacher in dataset.chemPhysTeachers) {
        for (var d = 0; d < AppConstants.schoolDays.length; d++) {
          expect(
            teacher.hasClassAt(d, AppConstants.excludedPeriodNumber),
            isFalse,
            reason: '${teacher.name} should not have a 7th period on day $d',
          );
        }
      }
    });
  });

  group('SmartSubstitutionEngine Rules & Performance', () {
    test('automatically excludes Period 7 coverage', () {
      final shaimaa = dataset.teacherById['t_shaimaa']!;
      final result = engine.evaluate(
        dataset: dataset,
        originalTeacher: shaimaa,
        dayIndex: 0,
        period: 7,
        mode: EngineMode.smart,
      );

      expect(result.isExcludedPeriod, isTrue);
      expect(result.canSubstitute, isFalse);
      expect(result.totalCandidates, 0);
    });

    test('matches exact 4-tier priority scenario for أ. شيماء عاطف Sun P3 (1/12ع)', () {
      final shaimaa = dataset.teacherById['t_shaimaa']!;
      final result = engine.evaluate(
        dataset: dataset,
        originalTeacher: shaimaa,
        dayIndex: 0,
        period: 3,
        mode: EngineMode.smart,
      );

      expect(result.canSubstitute, isTrue);
      expect(result.targetSection, '1/12ع');

      // Tier 1: Physics (3 free teachers: Nashwa, Bashayer, Mariam)
      final tier1 = result.groups[0].candidates;
      expect(tier1.length, 3);
      expect(tier1.first.teacher.id, 't_nashwa');
      expect(tier1.first.teachesSameGrade, isTrue);
      expect(tier1.first.actionType, SubstitutionActionType.internalReserve);

      // Tier 2: Chemistry (5 free teachers; Rasha teaches exact section 1/12ع)
      final tier2 = result.groups[1].candidates;
      expect(tier2.length, 5);
      expect(tier2.first.teacher.id, 't_rasha');
      expect(tier2.first.teachesSameSection, isTrue);
      expect(tier2.first.bestSuggestion?.isSameSection, isTrue);
      expect(tier2.first.bestSuggestion?.dayIndex, 1); // Monday
      expect(tier2.first.bestSuggestion?.period, 4); // Period 4

      // Tier 3: Bio/Geo (5 free teachers, all external swap)
      final tier3 = result.groups[2].candidates;
      expect(tier3.length, 5);
      expect(
        tier3.every(
          (c) => c.actionType == SubstitutionActionType.externalSwap,
        ),
        isTrue,
      );

      // Tier 4: Remaining school departments (67 free teachers)
      final tier4 = result.groups[3].candidates;
      expect(tier4.length, 67);
    });

    test('strictly excludes teachers attending department meetings (اجتماع)', () {
      // On Wednesday (day 3) Period 3, English dept has 'اجتماع'
      final shaimaa = dataset.teacherById['t_shaimaa']!;
      final result = engine.evaluate(
        dataset: dataset,
        originalTeacher: shaimaa,
        dayIndex: 3,
        period: 3,
        mode: EngineMode.smart,
      );

      final allCandidateIds = result.groups
          .expand((g) => g.candidates)
          .map((c) => c.teacher.departmentId)
          .toSet();
      expect(allCandidateIds.contains('english'), isFalse);
    });

    test('never suggests Period 7 or meeting slots as compensation', () {
      final shaimaa = dataset.teacherById['t_shaimaa']!;
      final result = engine.evaluate(
        dataset: dataset,
        originalTeacher: shaimaa,
        dayIndex: 0,
        period: 3,
        mode: EngineMode.smart,
      );

      for (final cand in result.groups.expand((g) => g.candidates)) {
        for (final slot in cand.suggestions) {
          expect(slot.period, lessThanOrEqualTo(6));
          expect(slot.section.contains(AppConstants.meetingMarker), isFalse);
          expect(shaimaa.isFreeAt(slot.dayIndex, slot.period), isTrue);
        }
      }
    });

    test('evaluates all 97 teachers in well under 15ms (performance budget)', () {
      final shaimaa = dataset.teacherById['t_shaimaa']!;
      final sw = Stopwatch()..start();
      for (var i = 0; i < 50; i++) {
        engine.evaluate(
          dataset: dataset,
          originalTeacher: shaimaa,
          dayIndex: 0,
          period: 3,
          mode: EngineMode.smart,
        );
      }
      sw.stop();
      final avgMs = sw.elapsedMicroseconds / 50 / 1000.0;
      expect(avgMs, lessThan(15.0));
    });
  });
}
