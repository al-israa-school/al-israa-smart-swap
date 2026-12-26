import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Reusable lightweight card container adapting smoothly to Light & Dark themes.
/// Avoids expensive Gaussian blur shadows & offscreen clip layers on Web/iOS PWA.
class SoftCard extends StatelessWidget {
  const SoftCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderColor,
    this.backgroundColor,
    this.gradient,
    this.topAccentColor,
    this.borderRadius = 16,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;
  final Color? backgroundColor;
  final Gradient? gradient;
  final Color? topAccentColor;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final resolvedBg = backgroundColor ?? palette.cardBg;
    final resolvedBorder = borderColor ?? palette.cardBorder;

    return Container(
      decoration: BoxDecoration(
        color: gradient == null ? resolvedBg : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: resolvedBorder),
        boxShadow: kIsWeb
            ? null
            : palette.isDark
            ? const <BoxShadow>[
                BoxShadow(
                  color: Color(0x22000000),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ]
            : const <BoxShadow>[
                BoxShadow(
                  color: Color(0x0D0D7377),
                  blurRadius: 10,
                  offset: Offset(0, 3),
                ),
              ],
      ),
      clipBehavior: topAccentColor != null ? Clip.hardEdge : Clip.none,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (topAccentColor != null)
            Container(height: 4, color: topAccentColor),
          Padding(padding: padding, child: child),
        ],
      ),
    );
  }
}
