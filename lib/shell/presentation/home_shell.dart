import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_header.dart';
import '../../features/auth/presentation/providers/access_provider.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/directory/presentation/screens/directory_screen.dart';
import '../../features/official_form/presentation/screens/official_form_screen.dart';
import '../../features/records/presentation/screens/records_screen.dart';
import '../../features/schedules/presentation/screens/schedules_screen.dart';
import '../../features/substitution_engine/presentation/providers/engine_providers.dart';
import '../../features/substitution_engine/presentation/screens/engine_screen.dart';

/// Root navigation shell rendering only the active tab for minimal memory
/// footprint and instant 60fps interactions on iOS Safari PWA, iOS & Android.
class HomeShell extends ConsumerWidget {
  const HomeShell({super.key});

  Widget _buildActiveTab(int index) {
    switch (index) {
      case 0:
        return const DashboardScreen(key: PageStorageKey<String>('tab_dashboard'));
      case 1:
        return const EngineScreen(key: PageStorageKey<String>('tab_engine'));
      case 2:
        return const SchedulesScreen(key: PageStorageKey<String>('tab_schedules'));
      case 3:
        return const DirectoryScreen(key: PageStorageKey<String>('tab_directory'));
      case 4:
        return const RecordsScreen(key: PageStorageKey<String>('tab_records'));
      case 5:
        return const OfficialFormScreen(key: PageStorageKey<String>('tab_form'));
      default:
        return const DashboardScreen(key: PageStorageKey<String>('tab_dashboard'));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeIndex = ref.watch(activeTabIndexProvider);
    final pendingCount = ref.watch(pendingCompensationsCountProvider);
    final isDemoMode = ref.watch(accessProvider.select((s) => s.isDemoMode));

    return Scaffold(
      body: Column(
        children: <Widget>[
          const AppBrandHeader(),
          if (isDemoMode) const _DemoModeBanner(),
          Expanded(
            child: RepaintBoundary(child: _buildActiveTab(activeIndex)),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: context.palette.cardBorder)),
        ),
        child: NavigationBar(
          selectedIndex: activeIndex,
          onDestinationSelected: (idx) =>
              ref.read(activeTabIndexProvider.notifier).state = idx,
          height: 66,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: <NavigationDestination>[
            const NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard_rounded),
              label: 'الرئيسية',
            ),
            const NavigationDestination(
              icon: Icon(Icons.bolt_outlined),
              selectedIcon: Icon(Icons.bolt_rounded),
              label: 'المحرّك',
            ),
            const NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              selectedIcon: Icon(Icons.calendar_month_rounded),
              label: 'الجداول',
            ),
            const NavigationDestination(
              icon: Icon(Icons.contacts_outlined),
              selectedIcon: Icon(Icons.contacts_rounded),
              label: 'الدليل',
            ),
            NavigationDestination(
              icon: _PendingBadgeIcon(
                icon: Icons.assignment_outlined,
                count: pendingCount,
              ),
              selectedIcon: _PendingBadgeIcon(
                icon: Icons.assignment_rounded,
                count: pendingCount,
              ),
              label: 'السجل',
            ),
            const NavigationDestination(
              icon: Icon(Icons.print_outlined),
              selectedIcon: Icon(Icons.print_rounded),
              label: 'النموذج',
            ),
          ],
        ),
      ),
    );
  }
}

class _DemoModeBanner extends ConsumerWidget {
  const _DemoModeBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: p.amberSoftBg,
        border: Border(bottom: BorderSide(color: p.amberBorder)),
      ),
      child: Row(
        children: <Widget>[
          Icon(Icons.science_rounded, size: 16, color: p.amberText),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              'وضع المعاينة التجريبي — الأسماء والأرقام افتراضية لحماية الخصوصية',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: p.amberText,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            key: const Key('demo-banner-login-button'),
            borderRadius: BorderRadius.circular(999),
            onTap: () => ref.read(accessProvider.notifier).lock(),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.gold600,
                borderRadius: BorderRadius.circular(999),
              ),
              child: const Text(
                'دخول القسم',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PendingBadgeIcon extends StatelessWidget {
  const _PendingBadgeIcon({required this.icon, required this.count});

  final IconData icon;
  final int count;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return Icon(icon);
    return Badge(
      label: Text('$count'),
      backgroundColor: AppColors.gold500,
      textColor: Colors.white,
      child: Icon(icon),
    );
  }
}
