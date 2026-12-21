import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/theme.dart';
class TeacherBottomNav extends StatelessWidget {
  final String currentRoute;

  const TeacherBottomNav({required this.currentRoute, super.key});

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
