import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../substitution_engine/presentation/providers/engine_providers.dart';

const String _accessModeKey = 'al_israa_access_mode_v2';
const String _pinHashKey = 'al_israa_pin_hash_v2';
const String _pinSalt = 'al_israa_smart_swap_v2::';

/// Required PIN length for the built-in iPhone-style numeric passcode keypad.
const int kPinLength = 4;

/// Optional salted SHA-256 hash injected at build time via
/// `--dart-define=SCHOOL_PIN_HASH=<hex>` from an encrypted CI secret.
/// No plaintext PIN ever exists in source code or public repositories.
const String kCompiledPinHash = String.fromEnvironment(
  'SCHOOL_PIN_HASH',
  defaultValue: '',
);

enum AccessMode { locked, school, demo }

enum PinChangeResult { success, wrongCurrentPin, invalidNewPin }

class AccessState {
  const AccessState({
    required this.mode,
    required this.hasConfiguredPin,
    required this.hasLocalCustomPin,
  });

  final AccessMode mode;
  final bool hasConfiguredPin;
  final bool hasLocalCustomPin;

  bool get isLocked => mode == AccessMode.locked;
  bool get isSchoolMode => mode == AccessMode.school;
  bool get isDemoMode => mode == AccessMode.demo;

  /// True on first launch when neither a build-time secret hash nor a local
  /// device PIN has been set yet; lets the user privately create their PIN.
  bool get needsInitialSetup => !hasConfiguredPin;

  AccessState copyWith({
    AccessMode? mode,
    bool? hasConfiguredPin,
    bool? hasLocalCustomPin,
  }) {
    return AccessState(
      mode: mode ?? this.mode,
      hasConfiguredPin: hasConfiguredPin ?? this.hasConfiguredPin,
      hasLocalCustomPin: hasLocalCustomPin ?? this.hasLocalCustomPin,
    );
  }
}

/// Preloaded at startup in `main.dart` so the access gate or unlocked shell
/// renders on frame 0 with zero flash.
final initialAccessModeProvider = Provider<AccessMode>(
  (ref) => AccessMode.locked,
);

/// Injectable configured SHA-256 hash (defaults to compile-time CI secret).
final configuredPinHashProvider = Provider<String>(
  (ref) => kCompiledPinHash.trim().toLowerCase(),
);

class AccessNotifier extends StateNotifier<AccessState> {
  AccessNotifier(
    this._prefs,
    AccessMode initialMode,
    String configuredPinHash,
  ) : _configuredPinHash = configuredPinHash.trim().toLowerCase(),
      super(
        AccessState(
          mode: initialMode,
          hasConfiguredPin:
              _prefs.containsKey(_pinHashKey) ||
              configuredPinHash.trim().isNotEmpty,
          hasLocalCustomPin: _prefs.containsKey(_pinHashKey),
        ),
      );

  final SharedPreferences _prefs;
  final String _configuredPinHash;

  String? get _activePinHash {
    final localHash = _prefs.getString(_pinHashKey);
    if (localHash != null && localHash.isNotEmpty) {
      return localHash;
    }
    return _configuredPinHash.isNotEmpty ? _configuredPinHash : null;
  }

  /// Normalizes Arabic-Indic (٠-٩) and Extended Arabic-Indic (۰-۹) digits to
  /// ASCII digits.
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

  /// Computes the salted SHA-256 hex digest of a PIN.
  static String hashPin(String rawPin) {
    final normalized = normalizeDigits(rawPin);
    return sha256.convert(utf8.encode('$_pinSalt$normalized')).toString();
  }

  static bool isValidPinFormat(String rawPin) {
    final normalized = normalizeDigits(rawPin);
    return RegExp('^\\d{$kPinLength}\$').hasMatch(normalized);
  }

  /// Constant-time string comparison to avoid timing leaks.
  static bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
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

  /// Privately creates and stores the device's hashed PIN on first launch when
  /// no build-time secret PIN is configured, then unlocks School Mode.
  Future<bool> setupInitialPin(String rawPin) async {
    if (!isValidPinFormat(rawPin)) return false;
    final hashed = hashPin(rawPin);
    await _prefs.setString(_pinHashKey, hashed);
    await _prefs.setString(_accessModeKey, AccessMode.school.name);
    state = state.copyWith(
      mode: AccessMode.school,
      hasConfiguredPin: true,
      hasLocalCustomPin: true,
    );
    return true;
  }

  Future<bool> unlockWithPin(String rawPin) async {
    final activeHash = _activePinHash;
    if (activeHash == null || !isValidPinFormat(rawPin)) {
      return false;
    }
    final enteredHash = hashPin(rawPin);
    if (!_constantTimeEquals(enteredHash, activeHash)) {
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
    final activeHash = _activePinHash;
    if (activeHash == null ||
        !isValidPinFormat(currentPin) ||
        !_constantTimeEquals(hashPin(currentPin), activeHash)) {
      return PinChangeResult.wrongCurrentPin;
    }
    if (!isValidPinFormat(newPin)) {
      return PinChangeResult.invalidNewPin;
    }
    await _prefs.setString(_pinHashKey, hashPin(newPin));
    state = state.copyWith(hasConfiguredPin: true, hasLocalCustomPin: true);
    return PinChangeResult.success;
  }
}

final accessProvider = StateNotifierProvider<AccessNotifier, AccessState>((
  ref,
) {
  final prefs = ref.watch(sharedPreferencesProvider);
  final initialMode = ref.watch(initialAccessModeProvider);
  final configuredHash = ref.watch(configuredPinHashProvider);
  return AccessNotifier(prefs, initialMode, configuredHash);
});
