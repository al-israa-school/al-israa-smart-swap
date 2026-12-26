import '../entities/substitution_record.dart';

/// Clean offline-first repository contract for substitution records.
/// Swap the implementation (e.g., Supabase/Firebase/SQLite) without touching
/// any domain or presentation code.
abstract interface class SubstitutionRepository {
  Future<List<SubstitutionRecord>> loadAll();
  Future<void> saveAll(List<SubstitutionRecord> records);
  Future<void> clear();
}
