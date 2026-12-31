import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/theme.dart';

class SuperAdminBottomNav extends StatelessWidget {
  final String currentRoute;

  const SuperAdminBottomNav({required this.currentRoute, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.colors.surface,
        border: Border(
          top: BorderSide(color: context.colors.border),
        ),
      ),
      child: BottomNavigationBar(
        backgroundColor: context.colors.surface,
        currentIndex: _getIndex(currentRoute),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: context.colors.primary,
        unselectedItemColor: context.colors.textSecondary,
        selectedLabelStyle: context.ts.labelSmall
            .copyWith(color: context.colors.primary, fontWeight: FontWeight.w600),
        unselectedLabelStyle: context.ts.labelSmall,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard_rounded),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.domain_outlined),
            activeIcon: Icon(Icons.domain_rounded),
            label: 'Orgs',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
        onTap: (i) => context.go([
          '/super-admin-dashboard',
          '/super-admin-orgs',
          '/super-admin-profile',
        ][i]),
      ),
    );
  }

  int _getIndex(String route) {
    if (route.contains('profile')) return 2;
    if (route.contains('orgs') || route.contains('super-admin-org')) return 1;
    return 0;
  }
}
