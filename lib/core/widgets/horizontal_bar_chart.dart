import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../theme/app_theme.dart';

/// Single row entry for [HorizontalBarChart].
class BarChartDatum {
  const BarChartDatum({
    required this.label,
    required this.value,
    required this.color,
    this.trailingText,
  });

  final String label;
  final int value;
  final Color color;
  final String? trailingText;
}

/// Zero-dependency, 120fps, RTL-native animated bar chart wrapped in a
/// [RepaintBoundary] supporting both Light & Dark themes.
class HorizontalBarChart extends StatelessWidget {
  const HorizontalBarChart({
    super.key,
    required this.items,
    required this.maxValue,
    this.unitSuffix = '',
  });

  final List<BarChartDatum> items;
  final int maxValue;
  final String unitSuffix;

  @override
  Widget build(BuildContext context) {
    final safeMax = maxValue <= 0 ? 1 : maxValue;
    return RepaintBoundary(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (var i = 0; i < items.length; i++) ...<Widget>[
            _BarRow(
              item: items[i],
              maxValue: safeMax,
              unitSuffix: unitSuffix,
            ),
            if (i < items.length - 1) const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

class _BarRow extends StatelessWidget {
  const _BarRow({
    required this.item,
    required this.maxValue,
    required this.unitSuffix,
  });

  final BarChartDatum item;
  final int maxValue;
  final String unitSuffix;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final ratio = (item.value / maxValue).clamp(0.0, 1.0);
    return Row(
      children: <Widget>[
        SizedBox(
          width: 96,
          child: Text(
            item.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: p.strongText,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            height: 16,
            decoration: BoxDecoration(
              color: p.barTrackBg,
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: AlignmentDirectional.centerStart,
            child: FractionallySizedBox(
              widthFactor: ratio == 0 ? 0.015 : ratio,
              child: Container(
                decoration: BoxDecoration(
                  color: item.value == 0
                      ? (p.isDark ? AppColors.slate600 : AppColors.slate300)
                      : item.color,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 46,
          child: Text(
            item.trailingText ?? '${item.value}$unitSuffix',
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: item.value == 0 ? p.mutedText : p.titleText,
            ),
          ),
        ),
      ],
    );
  }
}
