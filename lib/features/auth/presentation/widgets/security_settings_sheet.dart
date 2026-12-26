import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/access_provider.dart';
import 'pin_keypad.dart';

enum _PinChangeStep { idle, enterCurrent, enterNew }

/// Bottom sheet opened from the header Lock button to switch modes, lock the
/// app, or update the local department access PIN using the iPhone-safe keypad.
class SecuritySettingsSheet extends ConsumerStatefulWidget {
  const SecuritySettingsSheet({super.key});

  @override
  ConsumerState<SecuritySettingsSheet> createState() =>
      _SecuritySettingsSheetState();
}

class _SecuritySettingsSheetState extends ConsumerState<SecuritySettingsSheet> {
  _PinChangeStep _step = _PinChangeStep.idle;
  String _pinInput = '';
  String _verifiedCurrentPin = '';
  String? _feedback;
  bool _isError = false;

  Future<void> _handlePinCompleted(String completed) async {
    if (_step == _PinChangeStep.enterCurrent) {
      setState(() {
        _verifiedCurrentPin = completed;
        _pinInput = '';
        _step = _PinChangeStep.enterNew;
        _feedback = null;
        _isError = false;
      });
      return;
    }

    if (_step == _PinChangeStep.enterNew) {
      final result = await ref
          .read(accessProvider.notifier)
          .changePin(currentPin: _verifiedCurrentPin, newPin: completed);
      if (!mounted) return;
      switch (result) {
        case PinChangeResult.success:
          setState(() {
            _step = _PinChangeStep.idle;
            _pinInput = '';
            _verifiedCurrentPin = '';
            _isError = false;
            _feedback = 'تم تحديث رمز الدخول بنجاح وتشفيره محلياً على هذا الجهاز.';
          });
        case PinChangeResult.wrongCurrentPin:
          setState(() {
            _step = _PinChangeStep.enterCurrent;
            _pinInput = '';
            _verifiedCurrentPin = '';
            _isError = true;
            _feedback = 'الرمز الحالي غير صحيح. أعيدي إدخال الرمز الحالي.';
          });
        case PinChangeResult.invalidNewPin:
          setState(() {
            _pinInput = '';
            _isError = true;
            _feedback = 'يجب أن يتكون الرمز الجديد من $kPinLength أرقام.';
          });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final access = ref.watch(accessProvider);

    return Container(
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: p.cardBorder,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: <Widget>[
                Icon(
                  access.isDemoMode
                      ? Icons.science_rounded
                      : Icons.verified_user_rounded,
                  color: access.isDemoMode ? AppColors.gold600 : p.tealText,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    access.isDemoMode
                        ? 'الوضع التجريبي للمعاينة'
                        : 'إعدادات أمان وخصوصية القسم',
                    style: TextStyle(
                      color: p.titleText,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: access.isDemoMode ? p.amberSoftBg : p.tealSoftBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: access.isDemoMode ? p.amberBorder : p.tealBorder,
                ),
              ),
              child: Text(
                access.isDemoMode
                    ? 'أنتِ حالياً في الوضع التجريبي (الأسماء وأرقام الهواتف افتراضية). يمكنك الدخول للمنظومة الرسمية برمز القسم في أي وقت.'
                    : 'التطبيق مفتوح ببيانات قسم الكيمياء والفيزياء الرسمية. رمز الدخول محفوظ مشفّراً (SHA-256) محلياً على جهازك فقط.',
                style: TextStyle(
                  color: access.isDemoMode ? p.amberText : p.tealText,
                  fontSize: 12.5,
                  height: 1.5,
                ),
              ),
            ),
            if (_feedback != null) ...<Widget>[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _isError ? p.roseSoftBg : p.emeraldSoftBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _isError ? p.roseBorder : p.emeraldBorder,
                  ),
                ),
                child: Text(
                  _feedback!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _isError ? p.roseText : p.emeraldText,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
            if (access.isSchoolMode) ...<Widget>[
              const SizedBox(height: 14),
              OutlinedButton.icon(
                key: const Key('toggle-change-pin-button'),
                onPressed: () => setState(() {
                  if (_step == _PinChangeStep.idle) {
                    _step = _PinChangeStep.enterCurrent;
                    _pinInput = '';
                    _verifiedCurrentPin = '';
                    _feedback = null;
                  } else {
                    _step = _PinChangeStep.idle;
                    _pinInput = '';
                    _verifiedCurrentPin = '';
                  }
                }),
                icon: const Icon(Icons.password_rounded),
                label: Text(
                  _step == _PinChangeStep.idle
                      ? 'تغيير رمز الدخول (PIN)'
                      : 'إلغاء تغيير الرمز',
                ),
              ),
              if (_step != _PinChangeStep.idle) ...<Widget>[
                const SizedBox(height: 12),
                Text(
                  _step == _PinChangeStep.enterCurrent
                      ? '1️⃣ أدخلي رمز الدخول الحالي (4 أرقام):'
                      : '2️⃣ أدخلي رمز الدخول الجديد (4 أرقام):',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: p.titleText,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                PinKeypad(
                  keyPrefix: 'change-pin',
                  value: _pinInput,
                  hasError: _isError,
                  compact: true,
                  onChanged: (next) => setState(() {
                    _pinInput = next;
                    if (_isError && next.isNotEmpty) _isError = false;
                  }),
                  onCompleted: _handlePinCompleted,
                ),
              ],
              const SizedBox(height: 12),
              FilledButton.icon(
                key: const Key('lock-app-button'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.rose700,
                ),
                onPressed: () async {
                  Navigator.of(context).pop();
                  await ref.read(accessProvider.notifier).lock();
                },
                icon: const Icon(Icons.lock_rounded),
                label: const Text('قفل التطبيق الآن'),
              ),
            ] else ...<Widget>[
              const SizedBox(height: 14),
              FilledButton.icon(
                key: const Key('switch-to-school-login-button'),
                onPressed: () async {
                  Navigator.of(context).pop();
                  await ref.read(accessProvider.notifier).lock();
                },
                icon: const Icon(Icons.login_rounded),
                label: const Text('الانتقال لدخول القسم بالرمز'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
