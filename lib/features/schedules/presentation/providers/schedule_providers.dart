import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../auth/domain/services/demo_dataset_builder.dart';
import '../../../auth/presentation/providers/access_provider.dart';
import '../../data/repositories/local_schedule_repository.dart';
import '../../domain/entities/school_dataset.dart';
import '../../domain/repositories/schedule_repository.dart';

final scheduleRepositoryProvider = Provider<ScheduleRepository>((ref) {
  return LocalScheduleRepository();
});

/// Preloaded at bootstrap in `main.dart` with the official 97-teacher timetable.
final officialSchoolDatasetProvider = Provider<SchoolDataset>((ref) {
  throw UnimplementedError(
    'officialSchoolDatasetProvider must be overridden at app startup',
  );
});

/// Anonymized dataset derived on demand for Demo Mode and public store reviews.
final demoSchoolDatasetProvider = Provider<SchoolDataset>((ref) {
  final official = ref.watch(officialSchoolDatasetProvider);
  return DemoDatasetBuilder.buildFrom(official);
});

/// Active dataset consumed by all 6 screens: automatically serves anonymized
/// demo data when in [AccessMode.demo] and official data when unlocked.
final schoolDatasetProvider = Provider<SchoolDataset>((ref) {
  final isDemo = ref.watch(accessProvider.select((s) => s.isDemoMode));
  if (isDemo) {
    return ref.watch(demoSchoolDatasetProvider);
  }
  return ref.watch(officialSchoolDatasetProvider);
});

/// UI state for the 14-department School Schedules tab.
class SchedulesViewState {
  const SchedulesViewState({
    this.departmentId = AppConstants.chemPhysDeptId,
    this.selectedDayIndex = 0,
    this.showFullWeek = false,
    this.searchQuery = '',
  });

  final String departmentId;
  final int selectedDayIndex;
  final bool showFullWeek;
  final String searchQuery;

  SchedulesViewState copyWith({
    String? departmentId,
    int? selectedDayIndex,
    bool? showFullWeek,
    String? searchQuery,
  }) {
    return SchedulesViewState(
      departmentId: departmentId ?? this.departmentId,
      selectedDayIndex: selectedDayIndex ?? this.selectedDayIndex,
      showFullWeek: showFullWeek ?? this.showFullWeek,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class SchedulesViewNotifier extends StateNotifier<SchedulesViewState> {
  SchedulesViewNotifier() : super(const SchedulesViewState());

  void selectDepartment(String deptId) {
    if (state.departmentId == deptId) return;
    state = state.copyWith(departmentId: deptId, searchQuery: '');
  }

  void selectDay(int dayIndex) {
    state = state.copyWith(selectedDayIndex: dayIndex, showFullWeek: false);
  }

  void toggleFullWeek() {
    state = state.copyWith(showFullWeek: !state.showFullWeek);
  }

  void setFullWeek(bool value) {
    state = state.copyWith(showFullWeek: value);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }
}

final schedulesViewProvider =
    StateNotifierProvider<SchedulesViewNotifier, SchedulesViewState>((ref) {
      return SchedulesViewNotifier();
    });
