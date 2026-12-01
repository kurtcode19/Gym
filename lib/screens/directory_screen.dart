import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gym/auth/auth_provider.dart';
import 'package:gym/providers/customer_provider.dart';
import 'package:gym/providers/equipment_provider.dart';
import 'package:gym/providers/membership_plan_provider.dart';
import 'package:gym/providers/product_provider.dart';
import 'package:gym/providers/trainer_provider.dart';
import 'package:gym/screens/settings_screen.dart';
import 'package:gym/theme/app_theme.dart';
import 'package:gym/widgets/gym_icons.dart';
import 'package:gym/widgets/gym_ui.dart';

class DirectoryScreen extends StatelessWidget {
  const DirectoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final customerCount = context.watch<CustomerProvider>().customers.length;
    final planCount = context.watch<MembershipPlanProvider>().plans.length;
    final trainerCount = context.watch<TrainerProvider>().trainers.length;
    final productCount = context.watch<ProductProvider>().products.length;
    final equipmentCount =
        context.watch<EquipmentProvider>().equipmentList.length;

    final sections = [
      (
        title: 'Members & plans',
        items: [
          _DirItem(
            title: 'Customers',
            subtitle: '$customerCount registered profiles',
            icon: GymIconName.users,
            route: '/customers',
          ),
          _DirItem(
            title: 'Membership plans',
            subtitle: '$planCount pricing tiers',
            icon: GymIconName.layers,
            route: '/membership_plans',
          ),
        ],
      ),
      (
        title: 'Classes & training',
        items: [
          const _DirItem(
            title: 'Classes',
            subtitle: 'Group schedule and sessions',
            icon: GymIconName.calendar,
            route: '/classes',
          ),
          const _DirItem(
            title: 'Class bookings',
            subtitle: 'Calendar and attendance roster',
            icon: GymIconName.calendarCheck,
            route: '/class_bookings',
          ),
          _DirItem(
            title: 'Trainers',
            subtitle: '$trainerCount coaching staff',
            icon: GymIconName.stopwatch,
            route: '/trainers',
          ),
          const _DirItem(
            title: 'PT packages',
            subtitle: 'Session bundles and credits',
            icon: GymIconName.ticket,
            route: '/trainer_packages',
          ),
          const _DirItem(
            title: 'PT sessions',
            subtitle: '1-on-1 training logs',
            icon: GymIconName.barbell,
            route: '/pt_sessions',
          ),
          const _DirItem(
            title: 'Trainer payroll',
            subtitle: 'Calculate and record payouts',
            icon: GymIconName.wallet,
            route: '/trainer_payout',
          ),
        ],
      ),
      (
        title: 'Retail & cashflow',
        items: [
          const _DirItem(
            title: 'Sales',
            subtitle: 'POS transactions and top items',
            icon: GymIconName.receipt,
            route: '/sales',
          ),
          _DirItem(
            title: 'Inventory',
            subtitle: '$productCount retail products',
            icon: GymIconName.box,
            route: '/products',
          ),
          const _DirItem(
            title: 'Payments',
            subtitle: 'Membership dues ledger',
            icon: GymIconName.card,
            route: '/payments',
          ),
          const _DirItem(
            title: 'Expenses',
            subtitle: 'Rent, utilities, and salaries',
            icon: GymIconName.trendDown,
            route: '/expenses',
          ),
        ],
      ),
      (
        title: 'Facility & system',
        items: [
          _DirItem(
            title: 'Equipment',
            subtitle: '$equipmentCount tracked assets',
            icon: GymIconName.wrench,
            route: '/equipment',
          ),
          _DirItem(
            title: 'Settings & backup',
            subtitle: 'Database export and restore',
            icon: GymIconName.settings,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
          const _DirItem(
            title: 'About app',
            subtitle: 'Version and support info',
            icon: GymIconName.info,
            route: '/about',
          ),
        ],
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Directory'),
        actions: [
          TextButton.icon(
            onPressed: () {
              Provider.of<AuthProvider>(context, listen: false).logout();
            },
            icon: const GymIcon(
              GymIconName.lock,
              size: 16,
              color: AppColors.slate,
            ),
            label: Text(
              'Lock',
              style: AppTheme.bodyStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.slate,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
        itemCount: sections.length,
        separatorBuilder: (_, __) => const SizedBox(height: 22),
        itemBuilder: (context, index) {
          final section = sections[index];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GymSectionHeader(title: section.title),
              const SizedBox(height: 10),
              GymCard(
                child: Column(
                  children: List.generate(section.items.length, (i) {
                    final item = section.items[i];
                    return Column(
                      children: [
                        InkWell(
                          onTap: item.onTap ??
                              () => Navigator.pushNamed(context, item.route!),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 14),
                            child: Row(
                              children: [
                                GymIcon(
                                  item.icon,
                                  size: 20,
                                  color: AppColors.obsidian,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.title,
                                        style: AppTheme.bodyStyle(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 1),
                                      Text(
                                        item.subtitle,
                                        style: AppTheme.bodyStyle(
                                          fontSize: 12,
                                          color: AppColors.slate,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const GymIcon(
                                  GymIconName.chevronRight,
                                  size: 18,
                                  color: AppColors.slateLight,
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (i < section.items.length - 1)
                          const Padding(
                            padding: EdgeInsets.only(left: 50),
                            child: Divider(),
                          ),
                      ],
                    );
                  }),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DirItem {
  final String title;
  final String subtitle;
  final GymIconName icon;
  final String? route;
  final VoidCallback? onTap;

  const _DirItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.route,
    this.onTap,
  });
}
