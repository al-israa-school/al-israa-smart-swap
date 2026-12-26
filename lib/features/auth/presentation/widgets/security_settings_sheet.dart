import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/access_provider.dart';

/// Bottom sheet opened from the header Lock button to switch modes, lock the
/// app, or update the local department access PIN.
class SecuritySettingsSheet extends ConsumerStatefulWidget {
  const SecuritySettingsSheet({super.key});

  @override
  ConsumerState<SecuritySettingsSheet> createState() =>
      _SecuritySettingsSheetState();
}

class _SecuritySettingsSheetState extends ConsumerState<SecuritySettingsSheet> {
  final TextEditingController _currentPinCtrl = TextEditingController();
  final TextEditingController _newPinCtrl = TextEditingController();
  bool _showChangePin = false;
  String? _feedback;
  bool _isError = false;

  @override
  void dispose() {
    _currentPinCtrl.dispose();
    _newPinCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveNewPin() async {
    final result = await ref
        .read(accessProvider.notifier)
        .changePin(
          currentPin: _currentPinCtrl.text,
          newPin: _newPinCtrl.text,
        );
    if (!mounted) return;
    switch (result) {
      case PinChangeResult.success:
        _currentPinCtrl.clear();
        _newPinCtrl.clear();
        setState(() {
          _showChangePin = false;
          _isError = false;
          _feedback = 'تم تحديث رمز دخول القسم بنجاح على هذا الجهاز.';
        });
      case PinChangeResult.wrongCurrentPin:
        setState(() {
          _isError = true;
          _feedback = 'الرمز الحالي غير صحيح.';
        });
      case PinChangeResult.invalidNewPin:
        setState(() {
          _isError = true;
          _feedback = 'الرمز الجديد يجب أن يتكون من 4 إلى 8 أرقام فقط.';
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final access = ref.watch(accessProvider);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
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
                    color: access.isDemoMode
                        ? AppColors.gold600
                        : p.tealText,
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
                      : 'التطبيق مفتوح ببيانات قسم الكيمياء والفيزياء الرسمية. جميع السجلات ورمز الدخول محفوظة محلياً فقط ولا تُرسل لأي خادم خارجي.',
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
                  onPressed: () =>
                      setState(() => _showChangePin = !_showChangePin),
                  icon: const Icon(Icons.password_rounded),
                  label: Text(
                    _showChangePin ? 'إخفاء تغيير الرمز' : 'تغيير رمز الدخول (PIN)',
                  ),
                ),
                if (_showChangePin) ...<Widget>[
                  const SizedBox(height: 12),
                  TextField(
                    key: const Key('current-pin-field'),
                    controller: _currentPinCtrl,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'الرمز الحالي',
                      prefixIcon: Icon(Icons.lock_outline_rounded),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    key: const Key('new-pin-field'),
                    controller: _newPinCtrl,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'الرمز الجديد (4 إلى 8 أرقام)',
                      prefixIcon: Icon(Icons.vpn_key_outlined),
                    ),
                  ),
                  const SizedBox(height: 10),
                  FilledButton(
                    key: const Key('save-new-pin-button'),
                    onPressed: _saveNewPin,
                    child: const Text('حفظ الرمز الجديد'),
                  ),
                ],
                const SizedBox(height: 10),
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
      ),
    );
  }
}
