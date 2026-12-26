import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../data/repositories/local_schedule_repository.dart';
import '../../domain/entities/school_dataset.dart';
import '../../domain/repositories/schedule_repository.dart';

final scheduleRepositoryProvider = Provider<ScheduleRepository>((ref) {
  return LocalScheduleRepository();
});

/// Preloaded at bootstrap in `main.dart` so all screens read the 97-teacher
/// indexed dataset synchronously with zero loading spinners between tabs.
final schoolDatasetProvider = Provider<SchoolDataset>((ref) {
  throw UnimplementedError(
    'schoolDatasetProvider must be overridden at app startup',
  );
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
