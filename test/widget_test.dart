import 'dart:convert';
import 'dart:io';

import 'package:al_israa_smart_swap/app.dart';
import 'package:al_israa_smart_swap/core/theme/theme_provider.dart';
import 'package:al_israa_smart_swap/features/official_form/data/pdf/official_form_pdf_service.dart';
import 'package:al_israa_smart_swap/features/schedules/data/models/schedule_dto.dart';
import 'package:al_israa_smart_swap/features/schedules/presentation/providers/schedule_providers.dart';
import 'package:al_israa_smart_swap/features/substitution_engine/domain/entities/engine_models.dart';
import 'package:al_israa_smart_swap/features/substitution_engine/domain/entities/substitution_record.dart';
import 'package:al_israa_smart_swap/features/substitution_engine/presentation/providers/engine_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('App boots in Arabic RTL and switches smoothly across all 6 tabs', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    final jsonText = File(
      'assets/data/school_schedules.json',
    ).readAsStringSync();
    final dataset = ScheduleDatasetParser.parse(
      jsonDecode(jsonText) as Map<String, Object?>,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          sharedPreferencesProvider.overrideWithValue(prefs),
          schoolDatasetProvider.overrideWithValue(dataset),
        ],
        child: const AlIsraaSmartSwapApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Dashboard verifies core KPIs & brand header
    expect(find.text('منظومة التبديل الذكي والاحتياط'), findsOneWidget);
    expect(find.text('97'), findsOneWidget);
    expect(find.text('84'), findsOneWidget);

    // Switch through all 6 tabs
    for (final tabLabel in const <String>[
      'المحرّك',
      'الجداول',
      'الدليل',
      'السجل',
      'النموذج',
      'الرئيسية',
    ]) {
      await tester.tap(find.text(tabLabel));
      await tester.pumpAndSettle();
    }

    expect(find.text('توزيع ذكي، عادل، وموثّق خلال ثوانٍ'), findsOneWidget);
  });

  testWidgets(
    'Dark Mode toggle switches theme across all 6 tabs and persists preference',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final jsonText = File(
        'assets/data/school_schedules.json',
      ).readAsStringSync();
      final dataset = ScheduleDatasetParser.parse(
        jsonDecode(jsonText) as Map<String, Object?>,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            sharedPreferencesProvider.overrideWithValue(prefs),
            schoolDatasetProvider.overrideWithValue(dataset),
            initialThemeModeProvider.overrideWithValue(
              ThemeModeNotifier.readSaved(prefs),
            ),
          ],
          child: const AlIsraaSmartSwapApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Starts in Light Mode
      final initialContext = tester.element(find.byType(Scaffold).first);
      expect(Theme.of(initialContext).brightness, Brightness.light);

      // Tap Dark Mode toggle in header
      await tester.tap(find.byKey(const Key('theme-toggle-button')));
      await tester.pumpAndSettle();

      // Switches to Dark Mode and persists in SharedPreferences
      final darkContext = tester.element(find.byType(Scaffold).first);
      expect(Theme.of(darkContext).brightness, Brightness.dark);
      expect(ThemeModeNotifier.readSaved(prefs), ThemeMode.dark);

      // Navigate through every tab in Dark Mode with zero rendering issues
      for (final tabLabel in const <String>[
        'المحرّك',
        'الجداول',
        'الدليل',
        'السجل',
        'النموذج',
        'الرئيسية',
      ]) {
        await tester.tap(find.text(tabLabel));
        await tester.pumpAndSettle();
      }

      // Toggle back to Light Mode
      await tester.tap(find.byKey(const Key('theme-toggle-button')));
      await tester.pumpAndSettle();
      expect(ThemeModeNotifier.readSaved(prefs), ThemeMode.light);
    },
  );

  testWidgets('Generates valid offline Dual A4 Portrait PDF with Cairo & Logo', (
    WidgetTester tester,
  ) async {
    final pdfService = OfficialFormPdfService();
    const sampleRecord = SubstitutionRecord(
      id: 'rec_pdf_test',
      createdAtIso: '2026-12-26T09:00:00Z',
      dateIso: '2026-12-27',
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
      compensationSlot: CompensationSlot(
        dayIndex: 0,
        period: 1,
        section: '4/10',
        isSameSection: false,
        isSameGrade: false,
      ),
    );

    final dualBytes = await tester.runAsync(
      () => pdfService.buildPdfBytes(record: sampleRecord, dualCopy: true),
    );
    final blankBytes = await tester.runAsync(
      () => pdfService.buildPdfBytes(record: null, dualCopy: false),
    );

    expect(dualBytes, isNotNull);
    expect(blankBytes, isNotNull);
    expect(dualBytes!.length, greaterThan(10000));
    expect(blankBytes!.length, greaterThan(10000));
    // Verify PDF file signature (%PDF-)
    expect(utf8.decode(dualBytes.sublist(0, 5)), '%PDF-');
    expect(utf8.decode(blankBytes.sublist(0, 5)), '%PDF-');
  });
}
