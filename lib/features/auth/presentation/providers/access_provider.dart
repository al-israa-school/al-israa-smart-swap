import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../substitution_engine/presentation/providers/engine_providers.dart';

const String _accessModeKey = 'al_israa_access_mode_v1';
const String _customPinKey = 'al_israa_department_pin_v1';

/// Default access passcode for Al-Israa Chemistry & Physics department.
/// Teachers can change it locally at any time from the Security sheet.
const String kDefaultDepartmentPin = '2026';

enum AccessMode { locked, school, demo }

enum PinChangeResult { success, wrongCurrentPin, invalidNewPin }

class AccessState {
  const AccessState({required this.mode, required this.hasCustomPin});

  final AccessMode mode;
  final bool hasCustomPin;

  bool get isLocked => mode == AccessMode.locked;
  bool get isSchoolMode => mode == AccessMode.school;
  bool get isDemoMode => mode == AccessMode.demo;

  AccessState copyWith({AccessMode? mode, bool? hasCustomPin}) {
    return AccessState(
      mode: mode ?? this.mode,
      hasCustomPin: hasCustomPin ?? this.hasCustomPin,
    );
  }
}

/// Preloaded at startup in `main.dart` so the access gate or unlocked shell
/// renders on frame 0 with zero flash.
final initialAccessModeProvider = Provider<AccessMode>(
  (ref) => AccessMode.locked,
);

class AccessNotifier extends StateNotifier<AccessState> {
  AccessNotifier(this._prefs, AccessMode initialMode)
    : super(
        AccessState(
          mode: initialMode,
          hasCustomPin: _prefs.containsKey(_customPinKey),
        ),
      );

  final SharedPreferences _prefs;

  String get _activePin => _prefs.getString(_customPinKey) ?? kDefaultDepartmentPin;

  /// Normalizes Arabic-Indic (٠-٩) and Extended Arabic-Indic (۰-۹) digits to
  /// ASCII digits so Arabic keyboards on iOS & Android work seamlessly.
  static String normalizeDigits(String input) {
    final buffer = StringBuffer();
    for (final codeUnit in input.trim().codeUnits) {
      if (codeUnit >= 0x0660 && codeUnit <= 0x0669) {
        buffer.writeCharCode(0x30 + (codeUnit - 0x0660));
      } else if (codeUnit >= 0x06F0 && codeUnit <= 0x06F9) {
        buffer.writeCharCode(0x30 + (codeUnit - 0x06F0));
      } else {
        buffer.writeCharCode(codeUnit);
      }
    }
    return buffer.toString();
  }

  static AccessMode readSavedMode(SharedPreferences prefs) {
    final raw = prefs.getString(_accessModeKey);
    switch (raw) {
      case 'school':
        return AccessMode.school;
      case 'demo':
        return AccessMode.demo;
      default:
        return AccessMode.locked;
    }
  }

  Future<bool> unlockWithPin(String rawPin) async {
    final normalized = normalizeDigits(rawPin);
    if (normalized.isEmpty || normalized != _activePin) {
      return false;
    }
    state = state.copyWith(mode: AccessMode.school);
    await _prefs.setString(_accessModeKey, AccessMode.school.name);
    return true;
  }

  Future<void> enterDemoMode() async {
    state = state.copyWith(mode: AccessMode.demo);
    await _prefs.setString(_accessModeKey, AccessMode.demo.name);
  }

  Future<void> lock() async {
    state = state.copyWith(mode: AccessMode.locked);
    await _prefs.setString(_accessModeKey, AccessMode.locked.name);
  }

  Future<PinChangeResult> changePin({
    required String currentPin,
    required String newPin,
  }) async {
    final normalizedCurrent = normalizeDigits(currentPin);
    final normalizedNew = normalizeDigits(newPin);
    if (normalizedCurrent != _activePin) {
      return PinChangeResult.wrongCurrentPin;
    }
    if (!RegExp(r'^\d{4,8}$').hasMatch(normalizedNew)) {
      return PinChangeResult.invalidNewPin;
    }
    await _prefs.setString(_customPinKey, normalizedNew);
    state = state.copyWith(hasCustomPin: true);
    return PinChangeResult.success;
  }

  Future<void> resetPinToDefault() async {
    await _prefs.remove(_customPinKey);
    state = state.copyWith(hasCustomPin: false);
  }
}

final accessProvider = StateNotifierProvider<AccessNotifier, AccessState>((
  ref,
) {
  final prefs = ref.watch(sharedPreferencesProvider);
  final initialMode = ref.watch(initialAccessModeProvider);
  return AccessNotifier(prefs, initialMode);
});
