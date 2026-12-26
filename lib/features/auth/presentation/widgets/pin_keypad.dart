import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/access_provider.dart';

/// Tactile iPhone-style on-screen numeric PIN keypad + animated dots.
/// Works 100% reliably in iOS Safari Standalone PWA (`Add to Home Screen`),
/// native iOS, Android, and Desktop (also supports physical keyboard input)
/// without depending on WebKit's flaky soft-keyboard `<input type="password">`.
class PinKeypad extends StatefulWidget {
  const PinKeypad({
    required this.value,
    required this.onChanged,
    required this.onCompleted,
    this.hasError = false,
    this.compact = false,
    this.keyPrefix = 'pin',
    super.key,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onCompleted;
  final bool hasError;
  final bool compact;
  final String keyPrefix;

  @override
  State<PinKeypad> createState() => _PinKeypadState();
}

class _PinKeypadState extends State<PinKeypad> {
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _appendDigit(String digit) {
    if (widget.value.length >= kPinLength) return;
    final next = '${widget.value}$digit';
    widget.onChanged(next);
    if (next.length == kPinLength) {
      widget.onCompleted(next);
    }
  }

  void _backspace() {
    if (widget.value.isEmpty) return;
    widget.onChanged(widget.value.substring(0, widget.value.length - 1));
  }

  void _clear() {
    if (widget.value.isEmpty) return;
    widget.onChanged('');
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.backspace || key == LogicalKeyboardKey.delete) {
      _backspace();
      return KeyEventResult.handled;
    }
    final ch = event.character;
    if (ch != null && ch.length == 1) {
      final normalized = AccessNotifier.normalizeDigits(ch);
      if (RegExp(r'^[0-9]$').hasMatch(normalized)) {
        _appendDigit(normalized);
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final buttonHeight = widget.compact ? 46.0 : 52.0;
    final rowGap = widget.compact ? 8.0 : 10.0;

    return Focus(
      focusNode: _focusNode,
      autofocus: true,
      onKeyEvent: _handleKeyEvent,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          // Animated 4-dot PIN indicator (LTR so digits fill cleanly left-to-right)
          Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List<Widget>.generate(kPinLength, (index) {
                final filled = index < widget.value.length;
                final borderColor = widget.hasError
                    ? AppColors.rose700
                    : filled
                    ? AppColors.teal600
                    : p.cardBorder;
                final fillColor = widget.hasError
                    ? AppColors.rose700.withValues(alpha: 0.25)
                    : filled
                    ? AppColors.teal600
                    : p.cardBgAlt;

                return AnimatedContainer(
                  duration: const Duration(milliseconds: 140),
                  margin: const EdgeInsets.symmetric(horizontal: 9),
                  width: filled ? 18 : 16,
                  height: filled ? 18 : 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: fillColor,
                    border: Border.all(color: borderColor, width: 2),
                  ),
                );
              }),
            ),
          ),
          SizedBox(height: widget.compact ? 14 : 18),

          // 3x4 tactile numeric keypad (LTR like iOS Passcode screen)
          Directionality(
            textDirection: TextDirection.ltr,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 290),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  _buildRow(
                    const <String>['1', '2', '3'],
                    buttonHeight: buttonHeight,
                  ),
                  SizedBox(height: rowGap),
                  _buildRow(
                    const <String>['4', '5', '6'],
                    buttonHeight: buttonHeight,
                  ),
                  SizedBox(height: rowGap),
                  _buildRow(
                    const <String>['7', '8', '9'],
                    buttonHeight: buttonHeight,
                  ),
                  SizedBox(height: rowGap),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _KeypadActionButton(
                          key: Key('${widget.keyPrefix}-key-clear'),
                          height: buttonHeight,
                          label: 'مسح',
                          enabled: widget.value.isNotEmpty,
                          onTap: _clear,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _KeypadDigitButton(
                          key: Key('${widget.keyPrefix}-key-0'),
                          digit: '0',
                          height: buttonHeight,
                          onTap: () => _appendDigit('0'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _KeypadActionButton(
                          key: Key('${widget.keyPrefix}-key-backspace'),
                          height: buttonHeight,
                          icon: Icons.backspace_outlined,
                          tooltip: 'حذف رقم',
                          enabled: widget.value.isNotEmpty,
                          onTap: _backspace,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(List<String> digits, {required double buttonHeight}) {
    return Row(
      children: <Widget>[
        for (var i = 0; i < digits.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: _KeypadDigitButton(
              key: Key('${widget.keyPrefix}-key-${digits[i]}'),
              digit: digits[i],
              height: buttonHeight,
              onTap: () => _appendDigit(digits[i]),
            ),
          ),
        ],
      ],
    );
  }
}

class _KeypadDigitButton extends StatelessWidget {
  const _KeypadDigitButton({
    required this.digit,
    required this.height,
    required this.onTap,
    super.key,
  });

  final String digit;
  final double height;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Material(
      color: p.cardBgAlt,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: p.cardBorder),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: SizedBox(
          height: height,
          child: Center(
            child: Text(
              digit,
              style: TextStyle(
                color: p.strongText,
                fontSize: 21,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _KeypadActionButton extends StatelessWidget {
  const _KeypadActionButton({
    required this.height,
    required this.enabled,
    required this.onTap,
    this.label,
    this.icon,
    this.tooltip,
    super.key,
  });

  final double height;
  final bool enabled;
  final VoidCallback onTap;
  final String? label;
  final IconData? icon;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final fg = enabled ? p.tealText : p.mutedText.withValues(alpha: 0.45);
    final child = Material(
      color: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: enabled ? onTap : null,
        child: SizedBox(
          height: height,
          child: Center(
            child: icon != null
                ? Icon(icon, color: fg, size: 22)
                : Text(
                    label ?? '',
                    style: TextStyle(
                      color: fg,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
        ),
      ),
    );
    if (tooltip != null) {
      return Tooltip(message: tooltip, child: child);
    }
    return child;
  }
}
