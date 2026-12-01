import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:gym/models/trainer_package.dart';
import 'package:gym/providers/trainer_package_provider.dart';
import 'package:gym/screens/add_pt_session_screen.dart';
import 'package:gym/screens/add_trainer_package_screen.dart';
import 'package:gym/theme/app_theme.dart';
import 'package:gym/widgets/gym_icons.dart';
import 'package:gym/widgets/gym_ui.dart';

class TrainerPackagesScreen extends StatefulWidget {
  const TrainerPackagesScreen({super.key});

  @override
  State<TrainerPackagesScreen> createState() => _TrainerPackagesScreenState();
}

class _TrainerPackagesScreenState extends State<TrainerPackagesScreen> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PT packages')),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: GymSearchBar(
              hintText: 'Search by package, member, or trainer...',
              onChanged: (value) => setState(() => query = value.toLowerCase()),
            ),
          ),
          Expanded(
            child: Consumer<TrainerPackageProvider>(
              builder: (context, provider, _) {
                if (provider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                final filtered = provider.packages.where((p) {
                  return p.package.packageName.toLowerCase().contains(query) ||
                      p.customerName.toLowerCase().contains(query) ||
                      p.trainerName.toLowerCase().contains(query);
                }).toList();

                if (filtered.isEmpty) {
                  return GymEmptyState(
                    gymIcon: GymIconName.ticket,
                    title: 'No PT packages',
                    message:
                        'Create a personal training package to track session credits and expiry.',
                    actionLabel: 'New package',
                    onAction: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AddTrainerPackageScreen(),
                      ),
                    ),
                  );
                }

                return RefreshIndicator(
                  color: AppColors.accent,
                  onRefresh: () => provider.fetchPackages(),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = filtered[index];
                      final pkg = item.package;
                      return _packageCard(
                        context,
                        provider,
                        item,
                        pkg,
                        pkg.totalSessions == -1,
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        label: const Text('New package'),
        icon: const GymIcon(GymIconName.plus, size: 18, color: Colors.white),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddTrainerPackageScreen()),
        ),
      ),
    );
  }

  Widget _packageCard(
    BuildContext context,
    TrainerPackageProvider provider,
    DetailedTrainerPackage item,
    TrainerPackage pkg,
    bool isUnlimited,
  ) {
    final isExpired = pkg.endDate.isBefore(DateTime.now());

    return GestureDetector(
      onLongPress: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AddPTSessionScreen(
              preselectedCustomerId: pkg.customerId,
              preselectedTrainerId: pkg.trainerId,
              preselectedPackageId: pkg.packageId,
            ),
          ),
        );
      },
      child: GymCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: GymIcon(
                    isExpired ? GymIconName.clock : GymIconName.ticket,
                    color: isExpired ? AppColors.danger : AppColors.obsidian,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              pkg.packageName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.bodyStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          GymStatusBadge.forStatus(
                            isExpired ? 'Expired' : 'Active',
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${item.customerName} with ${item.trainerName}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.bodyStyle(
                          fontSize: 13,
                          color: AppColors.slate,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  icon: const GymIcon(
                    GymIconName.moreVert,
                    size: 18,
                    color: AppColors.slate,
                  ),
                  padding: EdgeInsets.zero,
                  onSelected: (value) {
                    if (value == 'edit') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AddTrainerPackageScreen(package: pkg),
                        ),
                      );
                    } else if (value == 'delete') {
                      _confirmDelete(context, provider, pkg);
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          GymIcon(GymIconName.edit,
                              size: 16, color: AppColors.obsidian),
                          SizedBox(width: 10),
                          Text('Edit package'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          GymIcon(GymIconName.trash,
                              size: 16, color: AppColors.danger),
                          SizedBox(width: 10),
                          Text('Delete package',
                              style: TextStyle(color: AppColors.danger)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (!isUnlimited && pkg.totalSessions > 0) ...[
              GymProgressBar(
                progress: (pkg.sessionsUsed / pkg.totalSessions).clamp(0.0, 1.0),
                color: isExpired ? AppColors.danger : AppColors.accent,
                height: 5,
              ),
              const SizedBox(height: 10),
            ] else ...[
              const Divider(),
              const SizedBox(height: 10),
            ],
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Expires ${DateFormat('MMM d, yyyy').format(pkg.endDate)}',
                  style: AppTheme.bodyStyle(
                    fontSize: 12,
                    color: AppColors.slate,
                    tabular: true,
                  ),
                ),
                Text(
                  isUnlimited
                      ? 'Unlimited (${pkg.sessionsUsed} used)'
                      : '${pkg.sessionsRemaining} left (${pkg.sessionsUsed}/${pkg.totalSessions})',
                  style: AppTheme.bodyStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isExpired ? AppColors.danger : AppColors.positive,
                    tabular: true,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(
    BuildContext context,
    TrainerPackageProvider provider,
    TrainerPackage pkg,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete package?'),
        content: const Text(
          'Existing PT sessions will remain, but they will no longer be linked to this package.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              provider.deletePackage(pkg.packageId);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Package deleted.')),
              );
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
