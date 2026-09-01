import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/theme.dart';
import '../../core/extensions/context_extensions.dart';

class TeacherBottomNav extends StatelessWidget {
  final String currentRoute;

  const TeacherBottomNav({required this.currentRoute, super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final primaryColor = isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final textSecondary = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final bgColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(
          top: BorderSide(color: isDark ? AppColors.borderDark : AppColors.borderLight),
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
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment_outlined),
            activeIcon: Icon(Icons.assignment_rounded),
            label: 'Exams',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
        onTap: (i) => context.go([
          '/teacher-dashboard',
          '/teacher-exams',
          '/teacher-profile',
        ][i]),
      ),
    );
  }

  int _getIndex(String route) {
    if (route.contains('teacher-dashboard')) return 0;
    if (route.contains('teacher-exams')) return 1;
    if (route.contains('teacher-profile')) return 2;
    return 0;
  }
}
