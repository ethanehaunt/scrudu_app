import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/theme.dart';
import '../../core/extensions/context_extensions.dart';

class AdminBottomNav extends StatelessWidget {
  final String currentRoute;

  const AdminBottomNav({required this.currentRoute, super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final primaryColor = isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final textSecondary =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final bgColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(
          top: BorderSide(
              color: isDark ? AppColors.borderDark : AppColors.borderLight),
        ),
      ),
      child: BottomNavigationBar(
        backgroundColor: bgColor,
        currentIndex: _getIndex(currentRoute),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: primaryColor,
        unselectedItemColor: textSecondary,
        selectedLabelStyle: AppTextStyles.labelSmall(isDark: isDark)
            .copyWith(color: primaryColor, fontWeight: FontWeight.w600),
        unselectedLabelStyle: AppTextStyles.labelSmall(isDark: isDark),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.grid_view_outlined),
            activeIcon: Icon(Icons.grid_view_rounded),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person_rounded),
            label: 'Teachers',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.groups_outlined),
            activeIcon: Icon(Icons.groups_rounded),
            label: 'Students',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.class_outlined),
            activeIcon: Icon(Icons.class_rounded),
            label: 'Classes',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.domain_outlined),
            activeIcon: Icon(Icons.domain_rounded),
            label: 'Org',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_circle_outlined),
            activeIcon: Icon(Icons.account_circle_rounded),
            label: 'Profile',
          ),
        ],
        onTap: (i) => context.go([
          '/admin-dashboard',
          '/admin-teachers',
          '/admin-students',
          '/admin-classes',
          '/admin-org',
          '/admin-profile',
        ][i]),
      ),
    );
  }

  int _getIndex(String route) {
    if (route.contains('admin-dashboard')) return 0;
    if (route.contains('admin-teachers')) return 1;
    if (route.contains('admin-students')) return 2;
    if (route.contains('admin-classes') || route.contains('admin-class/')) return 3;
    if (route.contains('admin-org')) return 4;
    if (route.contains('admin-profile')) return 5;
    return 0;
  }
}
