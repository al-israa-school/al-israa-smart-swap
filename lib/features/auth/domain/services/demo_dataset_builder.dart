import '../../../../core/constants/app_constants.dart';
import '../../../schedules/domain/entities/school_dataset.dart';
import '../../../schedules/domain/entities/teacher.dart';

/// Builds a privacy-safe, fully functional anonymized dataset for Demo Mode
/// and App Store / Google Play review. Preserves the authentic 14-department
/// timetable structure while replacing every personal name and phone number.
class DemoDatasetBuilder {
  const DemoDatasetBuilder._();

  static SchoolDataset buildFrom(SchoolDataset official) {
    final deptCounters = <String, int>{};
    var physicsIdx = 0;
    var chemistryIdx = 0;
    var demoPhoneSeq = 0;

    final demoTeachers = <Teacher>[];
    for (final teacher in official.teachers) {
      String anonymizedName;
      String? anonymizedPhone;

      if (teacher.isChemPhys) {
        demoPhoneSeq++;
        final seqStr = demoPhoneSeq.toString().padLeft(2, '0');
        anonymizedPhone = '500000$seqStr';

        if (teacher.isPhysics) {
          physicsIdx++;
          anonymizedName = teacher.isDepartmentHead
              ? 'رئيسة قسم تجريبية (فيزياء)'
              : 'معلمة فيزياء $physicsIdx';
        } else {
          chemistryIdx++;
          anonymizedName = 'معلمة كيمياء $chemistryIdx';
        }
      } else {
        final dept = official.departmentById[teacher.departmentId];
        final count = (deptCounters[teacher.departmentId] ?? 0) + 1;
        deptCounters[teacher.departmentId] = count;
        final deptLabel = dept?.shortName ?? 'القسم';
        anonymizedName = 'معلمة $deptLabel $count';
        anonymizedPhone = null;
      }

      demoTeachers.add(
        Teacher(
          id: teacher.id,
          name: anonymizedName,
          departmentId: teacher.departmentId,
          specialty: teacher.specialty,
          schedule: teacher.schedule,
          phone: anonymizedPhone,
          isDepartmentHead: teacher.isDepartmentHead,
        ),
      );
    }

    return SchoolDataset(
      version: '${official.version}-demo',
      departments: official.departments,
      teachers: List<Teacher>.unmodifiable(demoTeachers),
    );
  }

  /// Helper used in UI/tests to check whether the active dataset is demo data.
  static bool isDemoDataset(SchoolDataset dataset) =>
      dataset.version.endsWith('-demo') &&
      dataset.chemPhysTeachers.every(
        (t) =>
            t.departmentId == AppConstants.chemPhysDeptId &&
            (t.phone == null || t.phone!.startsWith('500000')),
      );
}
