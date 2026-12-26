import 'dart:convert';

import 'package:flutter/services.dart';

import '../../domain/entities/school_dataset.dart';
import '../../domain/repositories/schedule_repository.dart';
import '../models/schedule_dto.dart';

/// Offline bundled implementation of [ScheduleRepository].
/// Caches the pre-indexed [SchoolDataset] in memory after first load.
class LocalScheduleRepository implements ScheduleRepository {
  LocalScheduleRepository({AssetBundle? bundle})
    : _bundle = bundle ?? rootBundle;

  static const String assetPath = 'assets/data/school_schedules.json';

  final AssetBundle _bundle;
  SchoolDataset? _cached;

  @override
  Future<SchoolDataset> loadDataset() async {
    if (_cached != null) return _cached!;
    final rawText = await _bundle.loadString(assetPath);
    final decoded = jsonDecode(rawText);
    if (decoded is! Map<String, Object?>) {
      throw const FormatException('Invalid school_schedules.json root format');
    }
    _cached = ScheduleDatasetParser.parse(decoded);
    return _cached!;
  }
}
