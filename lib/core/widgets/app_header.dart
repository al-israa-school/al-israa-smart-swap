import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/presentation/providers/access_provider.dart';
import '../../features/auth/presentation/widgets/security_settings_sheet.dart';
import '../constants/app_colors.dart';
import '../constants/app_constants.dart';
import '../theme/app_theme.dart';
import '../theme/theme_provider.dart';

/// Branded top header showing Al-Israa Secondary School's circular gold-framed
/// logo, department title, motto pill, and one-tap Dark Mode toggle.
class AppBrandHeader extends ConsumerWidget {
  const AppBrandHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;
    final isDemo = ref.watch(accessProvider.select((s) => s.isDemoMode));

    return Container(
      decoration: BoxDecoration(
        gradient: palette.headerGradient,
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x33052426),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
          child: Row(
            children: <Widget>[
              Container(
                width: 48,
                height: 48,
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.gold400, width: 2),
                ),
                child: ClipOval(
                  child: Image.asset(
                    'assets/images/school_logo.png',
                    fit: BoxFit.contain,
                    cacheWidth: 144,
                    cacheHeight: 144,
                  ),
                ),
              ),
              const SizedBox(width: 11),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        Text(
                          AppConstants.appTitle,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                          ),
                        ),
                        _MottoBadge(),
                      ],
                    ),
                    SizedBox(height: 2),
                    Text(
                      '${AppConstants.departmentName} • ${AppConstants.schoolName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.teal100,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Tooltip(
                message: isDark ? 'التبديل للوضع النهاري' : 'التبديل للوضع الداكن',
                child: Material(
                  color: Colors.white.withValues(alpha: 0.14),
                  shape: CircleBorder(
                    side: BorderSide(
                      color: AppColors.gold400.withValues(alpha: 0.6),
                    ),
                  ),
                  child: InkWell(
                    key: const Key('theme-toggle-button'),
                    customBorder: const CircleBorder(),
                    onTap: () => ref.read(themeModeProvider.notifier).toggle(),
                    child: Padding(
                      padding: const EdgeInsets.all(8.5),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        transitionBuilder: (child, anim) => RotationTransition(
                          turns: anim,
                          child: FadeTransition(opacity: anim, child: child),
                        ),
                        child: Icon(
                          isDark
                              ? Icons.light_mode_rounded
                              : Icons.dark_mode_rounded,
                          key: ValueKey<bool>(isDark),
                          color: isDark ? AppColors.gold200 : Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Tooltip(
                message: isDemo ? 'الوضع التجريبي — دخول القسم' : 'الأمان وقفل التطبيق',
                child: Material(
                  color: Colors.white.withValues(alpha: 0.14),
                  shape: CircleBorder(
                    side: BorderSide(
                      color: AppColors.gold400.withValues(alpha: 0.6),
                    ),
                  ),
                  child: InkWell(
                    key: const Key('security-menu-button'),
                    customBorder: const CircleBorder(),
                    onTap: () => showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (_) => const Directionality(
                        textDirection: TextDirection.rtl,
                        child: SecuritySettingsSheet(),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(8.5),
                      child: Icon(
                        isDemo
                            ? Icons.science_rounded
                            : Icons.lock_outline_rounded,
                        color: isDemo ? AppColors.gold200 : Colors.white,
                        size: 20,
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

class _MottoBadge extends StatelessWidget {
  const _MottoBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.gold500,
        borderRadius: BorderRadius.circular(999),
      ),
      child: const Text(
        AppConstants.motto,
        style: TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
