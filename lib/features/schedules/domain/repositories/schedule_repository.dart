import '../entities/school_dataset.dart';

/// Contract for loading the school's departments and teacher timetables.
/// Can be backed by bundled offline JSON, SQLite, or a remote REST/Supabase API.
abstract interface class ScheduleRepository {
  Future<SchoolDataset> loadDataset();
}
