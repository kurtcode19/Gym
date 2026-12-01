import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:gym/models/membership_plan.dart';
import 'package:gym/providers/membership_plan_provider.dart';
import 'package:gym/screens/add_membership_plan_screen.dart';
import 'package:gym/theme/app_theme.dart';
import 'package:gym/utils/app_refresher.dart';
import 'package:gym/widgets/gym_icons.dart';
import 'package:gym/widgets/gym_ui.dart';

class MembershipPlansScreen extends StatelessWidget {
  const MembershipPlansScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Membership plans')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            child: GymSearchBar(
              hintText: 'Search plans...',
              onChanged: (query) {
                Provider.of<MembershipPlanProvider>(context, listen: false)
                    .searchMembershipPlans(query);
              },
            ),
          ),
          Consumer<MembershipPlanProvider>(
            builder: (context, planProvider, _) {
              if (planProvider.plans.isEmpty) return const SizedBox.shrink();
              final count = planProvider.plans.length;
              return Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                child: Row(
                  children: [
                    Text(
                      '$count ${count == 1 ? 'plan' : 'plans'}',
                      style: AppTheme.bodyStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.slate,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          Expanded(
            child: Consumer<MembershipPlanProvider>(
              builder: (context, planProvider, _) {
                if (planProvider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (planProvider.plans.isEmpty) {
                  return GymEmptyState(
                    gymIcon: GymIconName.layers,
                    title: 'No membership plans',
                    message:
                        'Create your first plan with pricing and duration to assign to members.',
                    actionLabel: 'Add plan',
                    onAction: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AddMembershipPlanScreen(),
                        ),
                      );
                    },
                  );
                }
                return RefreshIndicator(
                  color: AppColors.accent,
                  onRefresh: () => planProvider.fetchMembershipPlans(),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 96),
                    itemCount: planProvider.plans.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      return _buildPlanCard(
                        planProvider.plans[index],
                        planProvider,
                        context,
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
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddMembershipPlanScreen()),
          );
        },
        icon: const GymIcon(GymIconName.plus, size: 18, color: Colors.white),
        label: const Text('Add plan'),
      ),
    );
  }

  Widget _buildPlanCard(
    MembershipPlan plan,
    MembershipPlanProvider planProvider,
    BuildContext context,
  ) {
    final currency = NumberFormat.currency(locale: 'en_PH', symbol: '₱');
    final durationLabel =
        '${plan.durationValue} ${plan.durationUnit.toDisplayString()}${plan.durationValue > 1 ? 's' : ''}';

    return GymCard(
      padding: const EdgeInsets.all(14),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AddMembershipPlanScreen(plan: plan),
          ),
        );
      },
      child: Row(
        children: [
          const GymIcon(
            GymIconName.layers,
            color: AppColors.obsidian,
            size: 20,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  plan.planName,
                  style: AppTheme.bodyStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    GymStatusBadge(
                      label: currency.format(plan.monthlyFee),
                      foreground: AppColors.accent,
                      background: AppColors.accentSoft,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        durationLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.bodyStyle(
                          fontSize: 13,
                          color: AppColors.slate,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Total: ${currency.format(plan.monthlyFee * plan.durationValue)}',
                  style: AppTheme.bodyStyle(
                    fontSize: 12,
                    color: AppColors.slateLight,
                    tabular: true,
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
            onSelected: (value) {
              if (value == 'edit') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AddMembershipPlanScreen(plan: plan),
                  ),
                );
              } else if (value == 'delete') {
                _confirmDelete(context, planProvider, plan);
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem<String>(
                value: 'edit',
                child: Row(
                  children: [
                    GymIcon(GymIconName.edit, size: 16, color: AppColors.obsidian),
                    SizedBox(width: 10),
                    Text('Edit'),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'delete',
                child: Row(
                  children: [
                    GymIcon(GymIconName.trash, color: AppColors.danger, size: 16),
                    SizedBox(width: 10),
                    Text('Delete', style: TextStyle(color: AppColors.danger)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _confirmDelete(
    BuildContext context,
    MembershipPlanProvider planProvider,
    MembershipPlan plan,
  ) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Delete plan?'),
        content: Text(
          'Delete "${plan.planName}"? Existing memberships using this plan may be affected.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              planProvider.deleteMembershipPlan(plan.planId);
              Navigator.of(dialogCtx).pop();
              if (context.mounted) {
                await AppRefresher.refreshAll(context);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${plan.planName} deleted.')),
                );
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
