import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gym/screens/attendance_screen.dart';
import 'package:gym/screens/dashboard_screen.dart';
import 'package:gym/screens/directory_screen.dart';
import 'package:gym/screens/finance_report_screen.dart';
import 'package:gym/screens/memberships_screen.dart';
import 'package:gym/theme/app_theme.dart';
import 'package:gym/widgets/gym_icons.dart';

/// Persistent 5-tab application shell with a sleek floating Graphite navigation dock.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  void _selectTab(int index) {
    if (_currentIndex == index) return;
    HapticFeedback.selectionClick();
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(onSwitchTab: _selectTab),
      const MembershipsScreen(),
      const AttendanceScreen(),
      const FinanceReportScreen(),
      const DirectoryScreen(),
    ];

    const navItems = [
      (icon: GymIconName.desk, label: 'Desk'),
      (icon: GymIconName.members, label: 'Members'),
      (icon: GymIconName.floor, label: 'Floor'),
      (icon: GymIconName.reports, label: 'Reports'),
      (icon: GymIconName.directory, label: 'More'),
    ];

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
          child: Container(
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.obsidian,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: AppColors.borderDark, width: 1),
              boxShadow: AppShadows.dock,
            ),
            child: Row(
              children: List.generate(navItems.length, (i) {
                final item = navItems[i];
                final isSelected = _currentIndex == i;
                final iconColor = isSelected
                    ? AppColors.accentBright
                    : const Color(0xFF8B9098);
                final labelColor =
                    isSelected ? Colors.white : const Color(0xFF8B9098);

                return Expanded(
                  child: InkWell(
                    onTap: () => _selectTab(i),
                    borderRadius: BorderRadius.circular(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        GymIcon(
                          item.icon,
                          size: 20,
                          color: iconColor,
                          strokeWidth: isSelected ? 2.0 : 1.6,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.label,
                          style: AppTheme.bodyStyle(
                            fontSize: 10.5,
                            fontWeight:
                                isSelected ? FontWeight.w600 : FontWeight.w500,
                            color: labelColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
