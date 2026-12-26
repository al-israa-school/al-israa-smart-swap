import '../../../../core/constants/app_constants.dart';
import 'department.dart';
import 'teacher.dart';

/// Immutable, pre-indexed in-memory snapshot of the entire school timetable
/// (14 departments, 97 teachers) enabling O(1) lookups across all views.
class SchoolDataset {
  SchoolDataset({
    required this.version,
    required this.departments,
    required this.teachers,
  }) : departmentById = Map<String, Department>.unmodifiable({
         for (final d in departments) d.id: d,
       }),
       teacherById = Map<String, Teacher>.unmodifiable({
         for (final t in teachers) t.id: t,
       }),
       teachersByDepartment = Map<String, List<Teacher>>.unmodifiable({
         for (final d in departments)
           d.id: List<Teacher>.unmodifiable(
             teachers.where((t) => t.departmentId == d.id),
           ),
       }),
       chemPhysTeachers = List<Teacher>.unmodifiable(
         teachers.where((t) => t.departmentId == AppConstants.chemPhysDeptId),
       ),
       physicsCount = teachers.where((t) => t.isPhysics).length,
       chemistryCount = teachers.where((t) => t.isChemistry).length,
       physicsWeeklyLoad = teachers
           .where((t) => t.isPhysics)
           .fold<int>(0, (sum, t) => sum + t.weeklyLoad),
       chemistryWeeklyLoad = teachers
           .where((t) => t.isChemistry)
           .fold<int>(0, (sum, t) => sum + t.weeklyLoad);

  final String version;
  final List<Department> departments;
  final List<Teacher> teachers;

  final Map<String, Department> departmentById;
  final Map<String, Teacher> teacherById;
  final Map<String, List<Teacher>> teachersByDepartment;
  final List<Teacher> chemPhysTeachers;

  final int physicsCount;
  final int chemistryCount;
  final int physicsWeeklyLoad;
  final int chemistryWeeklyLoad;

  int get chemPhysWeeklyLoad => physicsWeeklyLoad + chemistryWeeklyLoad;

  Department? departmentOf(Teacher teacher) =>
      departmentById[teacher.departmentId];

  List<Teacher> teachersIn(String departmentId) =>
      teachersByDepartment[departmentId] ?? const <Teacher>[];
}
