import 'package:flutter/material.dart';

/// Brand and semantic color tokens matching Al-Israa Secondary School's
/// teal & gold visual identity.
abstract final class AppColors {
  static const Color pageBackground = Color(0xFFF0F8F9);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color cardBorder = Color(0xFFD7EAEC);

  // Teal brand scale
  static const Color teal50 = Color(0xFFEFFAFB);
  static const Color teal100 = Color(0xFFD7F2F4);
  static const Color teal200 = Color(0xFFB2E4E9);
  static const Color teal300 = Color(0xFF7CCFD8);
  static const Color teal500 = Color(0xFF14919B);
  static const Color teal600 = Color(0xFF0D7377);
  static const Color teal700 = Color(0xFF0A5C60);
  static const Color teal800 = Color(0xFF0D4A4E);
  static const Color teal900 = Color(0xFF103E42);
  static const Color tealDark = Color(0xFF094F52);

  // Gold brand scale
  static const Color gold100 = Color(0xFFFBF3DC);
  static const Color gold200 = Color(0xFFF5E2AE);
  static const Color gold400 = Color(0xFFDEB653);
  static const Color gold500 = Color(0xFFC9972C);
  static const Color gold600 = Color(0xFFA97B1E);

  // Semantic accents
  static const Color sky50 = Color(0xFFF0F9FF);
  static const Color sky100 = Color(0xFFE0F2FE);
  static const Color sky200 = Color(0xFFBAE6FD);
  static const Color sky300 = Color(0xFF7DD3FC);
  static const Color sky600 = Color(0xFF0284C7);
  static const Color sky700 = Color(0xFF0369A1);
  static const Color sky800 = Color(0xFF075985);
  static const Color sky900 = Color(0xFF0C4A6E);

  static const Color emerald50 = Color(0xFFECFDF5);
  static const Color emerald100 = Color(0xFFD1FAE5);
  static const Color emerald300 = Color(0xFF6EE7B7);
  static const Color emerald600 = Color(0xFF059669);
  static const Color emerald700 = Color(0xFF047857);
  static const Color emerald800 = Color(0xFF065F46);

  static const Color amber100 = Color(0xFFFEF3C7);
  static const Color amber300 = Color(0xFFFCD34D);
  static const Color amber700 = Color(0xFFB45309);
  static const Color amber800 = Color(0xFF92400E);

  static const Color rose50 = Color(0xFFFFF1F2);
  static const Color rose200 = Color(0xFFFECDD3);
  static const Color rose300 = Color(0xFFFDA4AF);
  static const Color rose700 = Color(0xFFBE123C);
  static const Color rose800 = Color(0xFF9F1239);

  static const Color slate50 = Color(0xFFF8FAFC);
  static const Color slate100 = Color(0xFFF1F5F9);
  static const Color slate200 = Color(0xFFE2E8F0);
  static const Color slate300 = Color(0xFFCBD5E1);
  static const Color slate400 = Color(0xFF94A3B8);
  static const Color slate500 = Color(0xFF64748B);
  static const Color slate600 = Color(0xFF475569);
  static const Color slate700 = Color(0xFF334155);
  static const Color slate800 = Color(0xFF1E293B);
  static const Color slate900 = Color(0xFF0F172A);

  static const Color inkPrimary = Color(0xFF133135);

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: <Color>[tealDark, teal600, teal500],
  );

  static Color parseHex(String hex, {Color fallback = slate100}) {
    final cleaned = hex.replaceFirst('#', '').trim();
    if (cleaned.length != 6) return fallback;
    final value = int.tryParse('FF$cleaned', radix: 16);
    return value == null ? fallback : Color(value);
  }
}
