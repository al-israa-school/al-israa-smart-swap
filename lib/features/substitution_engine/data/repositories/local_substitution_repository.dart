import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/substitution_record.dart';
import '../../domain/repositories/substitution_repository.dart';

/// Fast offline-first local storage for substitution records backed by
/// [SharedPreferences]. Keeps all domain code decoupled from storage details.
class LocalSubstitutionRepository implements SubstitutionRepository {
  const LocalSubstitutionRepository(this._prefs);

  static const String _storageKey = 'al_israa_substitution_records_v1';

  final SharedPreferences _prefs;

  @override
  Future<List<SubstitutionRecord>> loadAll() async {
    final raw = _prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      return const <SubstitutionRecord>[];
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List<Object?>) {
        return const <SubstitutionRecord>[];
      }
      final items = <SubstitutionRecord>[];
      for (final entry in decoded) {
        if (entry is Map<String, Object?>) {
          items.add(
            SubstitutionRecord.fromJson(Map<String, dynamic>.from(entry)),
          );
        }
      }
      return List<SubstitutionRecord>.unmodifiable(items);
    } on FormatException {
      return const <SubstitutionRecord>[];
    }
  }

  @override
  Future<void> saveAll(List<SubstitutionRecord> records) async {
    final payload = jsonEncode(
      records.map((r) => r.toJson()).toList(growable: false),
    );
    await _prefs.setString(_storageKey, payload);
  }

  @override
  Future<void> clear() async {
    await _prefs.remove(_storageKey);
  }
}
