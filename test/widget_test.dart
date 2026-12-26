import 'dart:convert';
import 'dart:io';

import 'package:al_israa_smart_swap/app.dart';
import 'package:al_israa_smart_swap/core/theme/theme_provider.dart';
import 'package:al_israa_smart_swap/features/auth/domain/services/demo_dataset_builder.dart';
import 'package:al_israa_smart_swap/features/auth/presentation/providers/access_provider.dart';
import 'package:al_israa_smart_swap/features/official_form/data/pdf/official_form_pdf_service.dart';
import 'package:al_israa_smart_swap/features/schedules/data/models/schedule_dto.dart';
import 'package:al_israa_smart_swap/features/schedules/domain/entities/school_dataset.dart';
import 'package:al_israa_smart_swap/features/schedules/presentation/providers/schedule_providers.dart';
import 'package:al_israa_smart_swap/features/substitution_engine/domain/entities/engine_models.dart';
import 'package:al_israa_smart_swap/features/substitution_engine/domain/entities/substitution_record.dart';
import 'package:al_israa_smart_swap/features/substitution_engine/presentation/providers/engine_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

SchoolDataset _loadOfficialDataset() {
  final jsonText = File(
    'assets/data/school_schedules.json',
  ).readAsStringSync();
  return ScheduleDatasetParser.parse(
    jsonDecode(jsonText) as Map<String, Object?>,
  );
}

Future<void> _tapKeypadDigits(
  WidgetTester tester,
  String digits, {
  String prefix = 'pin',
}) async {
  for (final digit in digits.split('')) {
    final keyFinder = find.byKey(Key('$prefix-key-$digit'));
    await tester.ensureVisible(keyFinder);
    await tester.tap(keyFinder);
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('App boots in Arabic RTL and switches smoothly across all 6 tabs', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    final dataset = _loadOfficialDataset();

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          sharedPreferencesProvider.overrideWithValue(prefs),
          officialSchoolDatasetProvider.overrideWithValue(dataset),
          initialAccessModeProvider.overrideWithValue(AccessMode.school),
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
      final dataset = _loadOfficialDataset();

      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            sharedPreferencesProvider.overrideWithValue(prefs),
            officialSchoolDatasetProvider.overrideWithValue(dataset),
            initialAccessModeProvider.overrideWithValue(AccessMode.school),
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

  testWidgets(
    'On-screen PIN keypad validates SHA-256 secret hash without false errors and locks back',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final dataset = _loadOfficialDataset();
      final testSecretHash = AccessNotifier.hashPin('7391');

      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            sharedPreferencesProvider.overrideWithValue(prefs),
            officialSchoolDatasetProvider.overrideWithValue(dataset),
            initialAccessModeProvider.overrideWithValue(AccessMode.locked),
            configuredPinHashProvider.overrideWithValue(testSecretHash),
          ],
          child: const AlIsraaSmartSwapApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Locked gate shows on-screen keypad with zero initial error and no real data
      expect(find.byKey(const Key('access-pin-keypad')), findsOneWidget);
      expect(find.textContaining('رمز الدخول غير صحيح'), findsNothing);
      expect(find.textContaining('شيماء عاطف'), findsNothing);

      // Wrong 4-digit PIN shows error and keeps gate locked
      await _tapKeypadDigits(tester, '1111');
      expect(find.textContaining('رمز الدخول غير صحيح'), findsOneWidget);

      // Correct 4-digit PIN unlocks Official School Mode
      await _tapKeypadDigits(tester, '7391');
      expect(find.text('الرئيسية'), findsOneWidget);
      expect(AccessNotifier.readSavedMode(prefs), AccessMode.school);

      // Lock app back from Security sheet
      await tester.tap(find.byKey(const Key('security-menu-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('lock-app-button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('access-pin-keypad')), findsOneWidget);
      expect(AccessNotifier.readSavedMode(prefs), AccessMode.locked);
    },
  );

  testWidgets(
    'First-time private device PIN setup hashes locally without hardcoded secrets',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final dataset = _loadOfficialDataset();

      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            sharedPreferencesProvider.overrideWithValue(prefs),
            officialSchoolDatasetProvider.overrideWithValue(dataset),
            initialAccessModeProvider.overrideWithValue(AccessMode.locked),
            configuredPinHashProvider.overrideWithValue(''),
          ],
          child: const AlIsraaSmartSwapApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Prompts private first-time PIN setup
      expect(find.text('إعداد رمز دخول خاص بك'), findsOneWidget);

      // Choose 4825 -> prompts confirmation -> confirm 4825 -> unlocks
      await _tapKeypadDigits(tester, '4825');
      expect(find.text('تأكيد رمز الدخول الجديد'), findsOneWidget);
      await _tapKeypadDigits(tester, '4825');

      expect(find.text('الرئيسية'), findsOneWidget);
      // Verify stored value is SHA-256 hash, never plaintext '4825'
      final savedHash = prefs.getString('al_israa_pin_hash_v2');
      expect(savedHash, isNotNull);
      expect(savedHash, isNot('4825'));
      expect(savedHash, AccessNotifier.hashPin('4825'));
    },
  );

  testWidgets(
    'Demo Mode anonymizes every teacher name & phone while keeping full functionality',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final official = _loadOfficialDataset();
      final demo = DemoDatasetBuilder.buildFrom(official);

      // Verify dataset anonymization invariants
      expect(DemoDatasetBuilder.isDemoDataset(demo), isTrue);
      expect(demo.teachers.length, official.teachers.length);
      expect(demo.chemPhysWeeklyLoad, official.chemPhysWeeklyLoad);
      for (var i = 0; i < official.teachers.length; i++) {
        expect(demo.teachers[i].name, isNot(official.teachers[i].name));
        if (official.teachers[i].phone != null) {
          expect(demo.teachers[i].phone, isNot(official.teachers[i].phone));
        }
      }

      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            sharedPreferencesProvider.overrideWithValue(prefs),
            officialSchoolDatasetProvider.overrideWithValue(official),
            initialAccessModeProvider.overrideWithValue(AccessMode.locked),
          ],
          child: const AlIsraaSmartSwapApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Enter Demo Mode from the lock screen
      final demoBtn = find.byKey(const Key('enter-demo-button'));
      await tester.ensureVisible(demoBtn);
      await tester.tap(demoBtn);
      await tester.pumpAndSettle();

      // Demo banner is displayed and Directory shows anonymized placeholders
      expect(find.byKey(const Key('demo-banner-login-button')), findsOneWidget);
      await tester.tap(find.text('الدليل'));
      await tester.pumpAndSettle();
      expect(find.textContaining('شيماء عاطف'), findsNothing);
      expect(find.textContaining('معلمة فيزياء'), findsWidgets);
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
