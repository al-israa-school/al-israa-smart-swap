import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_provider.dart';
import '../providers/access_provider.dart';

/// Privacy & access gate protecting school teachers' personal phone numbers
/// and official timetables behind the department PIN while offering an instant
/// anonymized Demo Mode for previews and App Store / Google Play review.
class AccessGateScreen extends ConsumerStatefulWidget {
  const AccessGateScreen({super.key});

  @override
  ConsumerState<AccessGateScreen> createState() => _AccessGateScreenState();
}

class _AccessGateScreenState extends ConsumerState<AccessGateScreen> {
  final TextEditingController _pinController = TextEditingController();
  bool _obscurePin = true;
  bool _submitting = false;
  String? _errorText;

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _submitPin() async {
    if (_submitting) return;
    setState(() {
      _submitting = true;
      _errorText = null;
    });

    final ok = await ref
        .read(accessProvider.notifier)
        .unlockWithPin(_pinController.text);

    if (!mounted) return;
    if (!ok) {
      setState(() {
        _submitting = false;
        _errorText = 'رمز الدخول غير صحيح. تأكدي من رمز قسم الكيمياء والفيزياء.';
      });
    } else {
      setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: p.headerGradient),
        child: SafeArea(
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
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
                            padding: const EdgeInsets.all(8.5),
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
                      horizontal: 20,
                      vertical: 10,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Container(
                            width: 78,
                            height: 78,
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.gold400,
                                width: 3,
                              ),
                              boxShadow: const <BoxShadow>[
                                BoxShadow(
                                  color: Color(0x44000000),
                                  blurRadius: 20,
                                  offset: Offset(0, 8),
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
                          const SizedBox(height: 10),
                          const Text(
                            AppConstants.appTitle,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 3),
                          const Text(
                            '${AppConstants.departmentName} • ${AppConstants.schoolName}',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.teal100,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 14),

                          // School PIN Access Card
                          Container(
                            padding: const EdgeInsets.all(16),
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
                                Text(
                                  'دخول منسوبات القسم',
                                  style: TextStyle(
                                    color: p.titleText,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'أدخلي رمز دخول القسم للوصول إلى الجداول الرسمية ودليل المعلمات (تُحفظ البيانات محلياً على جهازك فقط).',
                                  style: TextStyle(
                                    color: p.mutedText,
                                    fontSize: 12.5,
                                    height: 1.5,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                TextField(
                                  key: const Key('access-pin-field'),
                                  controller: _pinController,
                                  obscureText: _obscurePin,
                                  keyboardType: TextInputType.number,
                                  textInputAction: TextInputAction.done,
                                  onSubmitted: (_) => _submitPin(),
                                  onChanged: (_) {
                                    if (_errorText != null) {
                                      setState(() => _errorText = null);
                                    }
                                  },
                                  decoration: InputDecoration(
                                    labelText: 'رمز الدخول (PIN)',
                                    hintText: 'أدخلي الرمز المكون من 4 أرقام',
                                    prefixIcon: const Icon(
                                      Icons.lock_outline_rounded,
                                    ),
                                    suffixIcon: IconButton(
                                      tooltip: _obscurePin
                                          ? 'إظهار الرمز'
                                          : 'إخفاء الرمز',
                                      onPressed: () => setState(
                                        () => _obscurePin = !_obscurePin,
                                      ),
                                      icon: Icon(
                                        _obscurePin
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                      ),
                                    ),
                                  ),
                                ),
                                if (_errorText != null) ...<Widget>[
                                  const SizedBox(height: 10),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: p.roseSoftBg,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(color: p.roseBorder),
                                    ),
                                    child: Text(
                                      _errorText!,
                                      style: TextStyle(
                                        color: p.roseText,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 14),
                                FilledButton.icon(
                                  key: const Key('unlock-school-button'),
                                  onPressed: _submitting ? null : _submitPin,
                                  icon: const Icon(Icons.login_rounded),
                                  label: const Text('دخول المنظومة الرسمية'),
                                ),
                                const SizedBox(height: 14),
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
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Divider(color: p.cardBorder),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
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
                                const SizedBox(height: 6),
                                Text(
                                  'يعرض نفس المحرك الذكي والطباعة بأسماء وأرقام افتراضية لحماية خصوصية المعلمات.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: p.mutedText,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            '${AppConstants.motto} • ${AppConstants.district}',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.gold200,
                              fontSize: 11.5,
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
