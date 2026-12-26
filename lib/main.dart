import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/theme/theme_provider.dart';
import 'features/auth/presentation/providers/access_provider.dart';
import 'features/schedules/data/repositories/local_schedule_repository.dart';
import 'features/schedules/presentation/providers/schedule_providers.dart';
import 'features/substitution_engine/data/repositories/local_substitution_repository.dart';
import 'features/substitution_engine/presentation/providers/engine_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Keep status bar legible against our deep-teal branded header on iOS & Android.
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ),
  );

  // Parallel offline bootstrap: loads SharedPreferences & pre-indexes all 97
  // teachers before the first frame so tabs & saved theme open instantaneously.
  final scheduleRepo = LocalScheduleRepository();
  final prefsFuture = SharedPreferences.getInstance();
  final datasetFuture = scheduleRepo.loadDataset();

  final prefs = await prefsFuture;
  final dataset = await datasetFuture;
  final substitutionRepo = LocalSubstitutionRepository(prefs);
  final savedRecords = await substitutionRepo.loadAll();
  final savedThemeMode = ThemeModeNotifier.readSaved(prefs);
  final savedAccessMode = AccessNotifier.readSavedMode(prefs);

  runApp(
    ProviderScope(
      overrides: <Override>[
        sharedPreferencesProvider.overrideWithValue(prefs),
        scheduleRepositoryProvider.overrideWithValue(scheduleRepo),
        officialSchoolDatasetProvider.overrideWithValue(dataset),
        initialRecordsProvider.overrideWithValue(savedRecords),
        initialThemeModeProvider.overrideWithValue(savedThemeMode),
        initialAccessModeProvider.overrideWithValue(savedAccessMode),
      ],
      child: const AlIsraaSmartSwapApp(),
    ),
  );
}
