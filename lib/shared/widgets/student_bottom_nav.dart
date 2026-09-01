import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/theme.dart';
import '../../core/extensions/context_extensions.dart';

class StudentBottomNav extends StatelessWidget {
  final String currentRoute;

  const StudentBottomNav({
    required this.currentRoute,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final primaryColor = AppColors.primaryLight;
    final textSecondary =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final bgColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(
          top: BorderSide(
            color: isDark ? AppColors.borderDark : AppColors.borderLight,
          ),
        ),
      ),
      child: BottomNavigationBar(
        backgroundColor: bgColor,
        currentIndex: _getIndex(currentRoute),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: primaryColor,
        unselectedItemColor: textSecondary,
        selectedLabelStyle: AppTextStyles.labelSmall(isDark: isDark).copyWith(
          color: primaryColor,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: AppTextStyles.labelSmall(isDark: isDark),
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined),
            activeIcon: const Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.assignment_outlined),
            activeIcon: const Icon(Icons.assignment_rounded),
            label: 'Exams',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.trending_up_outlined),
            activeIcon: const Icon(Icons.trending_up_rounded),
            label: 'Progress',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person_outline),
            activeIcon: const Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
        onTap: (index) => _navigateTo(context, index),
      ),
    );
  }

  int _getIndex(String route) {
    if (route.contains('student-dashboard')) return 0;
    if (route.contains('student-exams')) return 1;
    if (route.contains('student-progress')) return 2;
    if (route.contains('student-profile')) return 3;
    return 0;
  }

  void _navigateTo(BuildContext context, int index) {
    final routes = [
      '/student-dashboard',
      '/student-exams',
      '/student-progress',
      '/student-profile',
    ];
    context.go(routes[index]);
  }
}
