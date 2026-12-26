import '../../domain/entities/department.dart';
import '../../domain/entities/school_dataset.dart';
import '../../domain/entities/teacher.dart';

/// Strictly typed parser converting bundled JSON into an indexed [SchoolDataset].
abstract final class ScheduleDatasetParser {
  static SchoolDataset parse(Map<String, Object?> root) {
    final version = root['version'] as String? ?? '2026-11-22';

    final rawDepts = root['departments'] as List<Object?>? ?? const <Object?>[];
    final departments = <Department>[];
    for (final item in rawDepts) {
      if (item is! Map<String, Object?>) continue;
      departments.add(
        Department(
          id: item['id'] as String? ?? '',
          icon: item['icon'] as String? ?? '🏫',
          name: item['name'] as String? ?? '',
          shortName: item['shortName'] as String? ?? '',
          bgColorHex: item['bgColor'] as String? ?? '#F8FAFC',
          borderColorHex: item['borderColor'] as String? ?? '#CBD5E1',
          accentColorHex: item['accentColor'] as String? ?? '#334155',
        ),
      );
    }

    final rawTeachers = root['teachers'] as List<Object?>? ?? const <Object?>[];
    final teachers = <Teacher>[];
    for (final item in rawTeachers) {
      if (item is! Map<String, Object?>) continue;
      final rawSchedule =
          item['schedule'] as List<Object?>? ?? const <Object?>[];
      final schedule = <List<String>>[];
      for (final dayRow in rawSchedule) {
        if (dayRow is! List<Object?>) {
          schedule.add(List<String>.filled(7, ''));
          continue;
        }
        schedule.add(
          List<String>.unmodifiable(
            dayRow.map((cell) => (cell as String? ?? '').trim()),
          ),
        );
      }

      teachers.add(
        Teacher(
          id: item['id'] as String? ?? '',
          name: item['name'] as String? ?? '',
          departmentId: item['departmentId'] as String? ?? '',
          specialty: item['specialty'] as String? ?? '',
          phone: item['phone'] as String?,
          isDepartmentHead: item['isDepartmentHead'] as bool? ?? false,
          schedule: List<List<String>>.unmodifiable(schedule),
        ),
      );
    }

    return SchoolDataset(
      version: version,
      departments: List<Department>.unmodifiable(departments),
      teachers: List<Teacher>.unmodifiable(teachers),
    );
  }
}
