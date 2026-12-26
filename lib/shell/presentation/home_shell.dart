import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_header.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/directory/presentation/screens/directory_screen.dart';
import '../../features/official_form/presentation/screens/official_form_screen.dart';
import '../../features/records/presentation/screens/records_screen.dart';
import '../../features/schedules/presentation/screens/schedules_screen.dart';
import '../../features/substitution_engine/presentation/providers/engine_providers.dart';
import '../../features/substitution_engine/presentation/screens/engine_screen.dart';

/// Root navigation shell keeping all 6 feature screens mounted in an
/// [IndexedStack] so tab switching is 0ms instant and preserves scroll state.
class HomeShell extends ConsumerWidget {
  const HomeShell({super.key});

  static const List<Widget> _pages = <Widget>[
    DashboardScreen(),
    EngineScreen(),
    SchedulesScreen(),
    DirectoryScreen(),
    RecordsScreen(),
    OfficialFormScreen(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeIndex = ref.watch(activeTabIndexProvider);
    final pendingCount = ref.watch(pendingCompensationsCountProvider);

    return Scaffold(
      body: Column(
        children: <Widget>[
          const AppBrandHeader(),
          Expanded(
            child: IndexedStack(index: activeIndex, children: _pages),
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
