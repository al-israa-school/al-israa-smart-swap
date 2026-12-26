import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_provider.dart';
import '../providers/access_provider.dart';
import '../widgets/pin_keypad.dart';

/// Privacy & access gate protecting school teachers' personal phone numbers
/// and official timetables behind a SHA-256 hashed PIN with an iPhone-native
/// on-screen numeric keypad (100% reliable in Safari Add-to-Home-Screen PWA)
/// plus an instant anonymized Demo Mode.
class AccessGateScreen extends ConsumerStatefulWidget {
  const AccessGateScreen({super.key});

  @override
  ConsumerState<AccessGateScreen> createState() => _AccessGateScreenState();
}

class _AccessGateScreenState extends ConsumerState<AccessGateScreen> {
  String _pinInput = '';
  String? _firstSetupPin;
  bool _submitting = false;
  String? _errorText;

  Future<void> _onPinCompleted(String completedPin) async {
    if (_submitting) return;
    final access = ref.read(accessProvider);

    if (access.needsInitialSetup) {
      // Two-step private PIN setup on first launch (never stored in plaintext)
      if (_firstSetupPin == null) {
        setState(() {
          _firstSetupPin = completedPin;
          _pinInput = '';
          _errorText = null;
        });
        return;
      }

      if (completedPin != _firstSetupPin) {
        setState(() {
          _firstSetupPin = null;
          _pinInput = '';
          _errorText = 'الرمزان غير متطابقين. أعيدي اختيار رمز من 4 أرقام.';
        });
        return;
      }

      setState(() {
        _submitting = true;
        _errorText = null;
      });
      await ref.read(accessProvider.notifier).setupInitialPin(completedPin);
      if (mounted) {
        setState(() {
          _submitting = false;
          _pinInput = '';
          _firstSetupPin = null;
        });
      }
      return;
    }

    // Standard SHA-256 PIN unlock
    setState(() {
      _submitting = true;
      _errorText = null;
    });
    final ok = await ref
        .read(accessProvider.notifier)
        .unlockWithPin(completedPin);

    if (!mounted) return;
    if (!ok) {
      setState(() {
        _submitting = false;
        _pinInput = '';
        _errorText = 'رمز الدخول غير صحيح. أعيدي المحاولة.';
      });
    } else {
      setState(() {
        _submitting = false;
        _pinInput = '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;
    final access = ref.watch(accessProvider);
    final isSetupConfirm = access.needsInitialSetup && _firstSetupPin != null;

    final String headingText;
    final String subtitleText;
    if (access.needsInitialSetup) {
      if (isSetupConfirm) {
        headingText = 'تأكيد رمز الدخول الجديد';
        subtitleText = 'أعيدي إدخال الـ $kPinLength أرقام لتأكيد الحفظ على جهازك.';
      } else {
        headingText = 'إعداد رمز دخول خاص بك';
        subtitleText =
            'اختاري رمزاً سرياً من $kPinLength أرقام لحماية بيانات المعلمات على جهازك (يُحفظ مشفّراً محلياً فقط).';
      }
    } else {
      headingText = 'دخول منسوبات القسم';
      subtitleText =
          'أدخلي رمز دخول القسم المكون من $kPinLength أرقام للوصول إلى الجداول والدليل الرسمي.';
    }

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: p.headerGradient),
        child: SafeArea(
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: AppColors.gold400.withValues(alpha: 0.55),
                        ),
                      ),
                      child: const Text(
                        '🔒 بوابة خصوصية القسم',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Tooltip(
                      message: isDark
                          ? 'التبديل للوضع النهاري'
                          : 'التبديل للوضع الداكن',
                      child: Material(
                        color: Colors.white.withValues(alpha: 0.14),
                        shape: CircleBorder(
                          side: BorderSide(
                            color: AppColors.gold400.withValues(alpha: 0.6),
                          ),
                        ),
                        child: InkWell(
                          key: const Key('gate-theme-toggle-button'),
                          customBorder: const CircleBorder(),
                          onTap: () =>
                              ref.read(themeModeProvider.notifier).toggle(),
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: Icon(
                              isDark
                                  ? Icons.light_mode_rounded
                                  : Icons.dark_mode_rounded,
                              color: isDark ? AppColors.gold200 : Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 8,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Container(
                            width: 66,
                            height: 66,
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.gold400,
                                width: 2.5,
                              ),
                              boxShadow: const <BoxShadow>[
                                BoxShadow(
                                  color: Color(0x44000000),
                                  blurRadius: 16,
                                  offset: Offset(0, 6),
                                ),
                              ],
                            ),
                            child: ClipOval(
                              child: Image.asset(
                                'assets/images/school_logo.png',
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            AppConstants.appTitle,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            '${AppConstants.departmentName} • ${AppConstants.schoolName}',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.teal100,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // PIN Access Card with built-in iPhone-style Keypad
                          Container(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
                            decoration: BoxDecoration(
                              color: p.cardBg,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: p.cardBorder),
                              boxShadow: const <BoxShadow>[
                                BoxShadow(
                                  color: Color(0x33041C1E),
                                  blurRadius: 24,
                                  offset: Offset(0, 10),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: <Widget>[
                                    if (isSetupConfirm)
                                      IconButton(
                                        tooltip: 'تغيير الرمز المختار',
                                        onPressed: () => setState(() {
                                          _firstSetupPin = null;
                                          _pinInput = '';
                                          _errorText = null;
                                        }),
                                        icon: const Icon(
                                          Icons.arrow_back_rounded,
                                          size: 20,
                                        ),
                                      ),
                                    Expanded(
                                      child: Text(
                                        headingText,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: p.titleText,
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  subtitleText,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: p.mutedText,
                                    fontSize: 12,
                                    height: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                PinKeypad(
                                  key: const Key('access-pin-keypad'),
                                  value: _pinInput,
                                  hasError: _errorText != null,
                                  compact: true,
                                  onChanged: (next) => setState(() {
                                    _pinInput = next;
                                    if (_errorText != null && next.isNotEmpty) {
                                      _errorText = null;
                                    }
                                  }),
                                  onCompleted: _onPinCompleted,
                                ),
                                if (_errorText != null) ...<Widget>[
                                  const SizedBox(height: 10),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: p.roseSoftBg,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(color: p.roseBorder),
                                    ),
                                    child: Text(
                                      _errorText!,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: p.roseText,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 12),
                                Row(
                                  children: <Widget>[
                                    Expanded(
                                      child: Divider(color: p.cardBorder),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                      ),
                                      child: Text(
                                        'أو للمعاينة بدون رمز',
                                        style: TextStyle(
                                          color: p.mutedText,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Divider(color: p.cardBorder),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                OutlinedButton.icon(
                                  key: const Key('enter-demo-button'),
                                  onPressed: () => ref
                                      .read(accessProvider.notifier)
                                      .enterDemoMode(),
                                  icon: const Icon(Icons.science_outlined),
                                  label: const Text(
                                    'الوضع التجريبي (بيانات افتراضية)',
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            '${AppConstants.motto} • ${AppConstants.district}',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.gold200,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
