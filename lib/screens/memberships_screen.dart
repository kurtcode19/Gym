import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:gym/models/membership.dart';
import 'package:gym/providers/membership_provider.dart';
import 'package:gym/screens/add_membership_screen.dart';
import 'package:gym/screens/add_payment_screen.dart';
import 'package:gym/theme/app_theme.dart';
import 'package:gym/utils/email_sender.dart';
import 'package:gym/widgets/gym_ui.dart';

class MembershipsScreen extends StatefulWidget {
  const MembershipsScreen({super.key});

  @override
  State<MembershipsScreen> createState() => _MembershipsScreenState();
}

class _MembershipsScreenState extends State<MembershipsScreen> {
  bool _filtersExpanded = false;

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<MembershipProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Memberships')),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Column(
              children: [
                GymSearchBar(
                  hintText: 'Search by member or plan...',
                  onChanged: provider.searchMemberships,
                  trailing: InkWell(
                    onTap: () =>
                        setState(() => _filtersExpanded = !_filtersExpanded),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: Container(
                      height: 48,
                      width: 48,
                      decoration: BoxDecoration(
                        color: _filtersExpanded
                            ? AppColors.obsidian
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(
                          color: _filtersExpanded
                              ? AppColors.obsidian
                              : AppColors.border,
                        ),
                      ),
                      child: Icon(
                        _filtersExpanded
                            ? Icons.tune_rounded
                            : Icons.filter_list_rounded,
                        color: _filtersExpanded
                            ? Colors.white
                            : AppColors.obsidian,
                        size: 20,
                      ),
                    ),
                  ),
                ),
                AnimatedCrossFade(
                  firstChild: const SizedBox.shrink(),
                  secondChild: Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: SizedBox(
                      height: 38,
                      child: _buildFilterOptions(provider),
                    ),
                  ),
                  crossFadeState: _filtersExpanded
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  duration: const Duration(milliseconds: 200),
                ),
              ],
            ),
          ),
          Consumer<MembershipProvider>(
            builder: (_, prov, __) {
              if (prov.memberships.isEmpty) return const SizedBox.shrink();
              final active = prov.memberships
                  .where((m) => m.membership.status.toLowerCase() == 'active')
                  .length;

              return Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${prov.memberships.length} memberships',
                      style: AppTheme.bodyStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.slate,
                      ),
                    ),
                    if (active > 0)
                      GymStatusBadge(
                        label: '$active active',
                        foreground: AppColors.positive,
                        background: AppColors.positiveSoft,
                      ),
                  ],
                ),
              );
            },
          ),
          Expanded(
            child: provider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : provider.memberships.isEmpty
                    ? GymEmptyState(
                        icon: Icons.card_membership_outlined,
                        title: 'No memberships found',
                        message:
                            'Assign a membership plan to a customer or adjust your active filter.',
                        actionLabel: 'New membership',
                        onAction: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AddMembershipScreen(),
                            ),
                          );
                        },
                      )
                    : RefreshIndicator(
                        color: AppColors.accent,
                        onRefresh: () => provider.fetchMemberships(),
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 2, 16, 96),
                          itemCount: provider.memberships.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            return _membershipCard(
                                context, provider, provider.memberships[index]);
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        label: const Text('New membership'),
        icon: const Icon(Icons.add_rounded),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddMembershipScreen()),
          );
        },
      ),
    );
  }

  Widget _membershipCard(
    BuildContext ctx,
    MembershipProvider provider,
    DetailedMembership d,
  ) {
    final m = d.membership;
    final expired = m.status.toLowerCase() == 'expired' ||
        m.status.toLowerCase() == 'cancelled';
    final fullName = '${d.customerFirstName} ${d.customerLastName}';

    return GymCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GymAvatar(name: fullName, size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            fullName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.bodyStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.obsidian,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        GymStatusBadge.forStatus(m.status),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      d.planName,
                      style: AppTheme.bodyStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.accent,
                      ),
                    ),
                    const SizedBox(height: 6),
                    _buildDurationProgress(m),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                icon:
                    const Icon(Icons.more_vert_rounded, color: AppColors.slate),
                padding: EdgeInsets.zero,
                onSelected: (value) {
                  if (value == 'renew') {
                    Navigator.push(
                      ctx,
                      MaterialPageRoute(
                        builder: (_) =>
                            AddMembershipScreen(membership: m, isRenewal: true),
                      ),
                    );
                  } else if (value == 'payment') {
                    Navigator.push(
                      ctx,
                      MaterialPageRoute(
                        builder: (_) => AddPaymentScreen(
                            preSelectedMembershipId: m.membershipId),
                      ),
                    );
                  } else if (value == 'edit') {
                    Navigator.push(
                      ctx,
                      MaterialPageRoute(
                        builder: (_) => AddMembershipScreen(membership: m),
                      ),
                    );
                  } else if (value == 'delete') {
                    _confirmDelete(ctx, provider, m);
                  }
                },
                itemBuilder: (_) => [
                  if (expired)
                    const PopupMenuItem(
                      value: 'renew',
                      child: Row(
                        children: [
                          Icon(Icons.autorenew_rounded,
                              color: AppColors.positive, size: 18),
                          SizedBox(width: 10),
                          Text('Renew'),
                        ],
                      ),
                    ),
                  if (!expired)
                    const PopupMenuItem(
                      value: 'payment',
                      child: Row(
                        children: [
                          Icon(Icons.payments_outlined,
                              color: AppColors.accent, size: 18),
                          SizedBox(width: 10),
                          Text('Record payment'),
                        ],
                      ),
                    ),
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 18),
                        SizedBox(width: 10),
                        Text('Edit'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline_rounded,
                            color: AppColors.danger, size: 18),
                        SizedBox(width: 10),
                        Text('Delete',
                            style: TextStyle(color: AppColors.danger)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (m.isExpiringSoon) ...[
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              icon: const Icon(Icons.mail_outline_rounded,
                  size: 18, color: AppColors.warning),
              label: Text(
                'Send expiry reminder',
                style: AppTheme.bodyStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.warning,
                ),
              ),
              style: OutlinedButton.styleFrom(
                backgroundColor: AppColors.warningSoft,
                side: BorderSide(color: AppColors.warning.withValues(alpha: 0.3)),
                minimumSize: const Size(double.infinity, 40),
              ),
              onPressed: () async {
                try {
                  await sendExpiryEmail(
                    email: d.customerEmail,
                    memberName: fullName,
                    expiryDate: m.endDate,
                  );
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Email app opened.')),
                  );
                } catch (e) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Could not open email: $e'),
                      backgroundColor: AppColors.danger,
                    ),
                  );
                }
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDurationProgress(Membership m) {
    final now = DateTime.now();
    final totalDays = m.endDate.difference(m.startDate).inDays;
    final remainingDays = m.endDate.difference(now).inDays;
    final progress = totalDays <= 0
        ? 0.0
        : (remainingDays / totalDays).clamp(0.0, 1.0);

    final Color barColor;
    final String remainingText;
    if (remainingDays < 0) {
      barColor = AppColors.danger;
      remainingText = 'Ended ${DateFormat('MMM d').format(m.endDate)}';
    } else if (m.isExpiringSoon) {
      barColor = AppColors.warning;
      remainingText = remainingDays == 0 ? 'Ends today' : '$remainingDays days left';
    } else {
      barColor = AppColors.accent;
      remainingText = '$remainingDays days left';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "${DateFormat('MMM d').format(m.startDate)} – ${DateFormat('MMM d, yyyy').format(m.endDate)}",
              style: AppTheme.bodyStyle(
                fontSize: 11.5,
                color: AppColors.slate,
                tabular: true,
              ),
            ),
            Text(
              remainingText,
              style: AppTheme.bodyStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: barColor,
                tabular: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        GymProgressBar(progress: progress, color: barColor, height: 4),
      ],
    );
  }

  void _confirmDelete(
    BuildContext context,
    MembershipProvider provider,
    Membership m,
  ) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete membership?'),
        content: const Text(
            'This membership record will be permanently removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              provider.deleteMembership(m.membershipId);
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Membership deleted.')),
              );
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterOptions(MembershipProvider provider) {
    const filters = [
      'All',
      'Active',
      'Pending',
      'Expired',
      'Cancelled',
      'Expiring Soon',
      'Expired This Month',
    ];

    return ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: filters.length,
      separatorBuilder: (_, __) => const SizedBox(width: 8),
      itemBuilder: (_, i) {
        final label = filters[i];
        final isSelected = provider.currentFilter == label;
        return ChoiceChip(
          label: Text(label),
          selected: isSelected,
          showCheckmark: false,
          selectedColor: AppColors.obsidian,
          backgroundColor: AppColors.surface,
          labelStyle: AppTheme.bodyStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : AppColors.obsidian,
          ),
          side: BorderSide(
            color: isSelected ? AppColors.obsidian : AppColors.border,
          ),
          onSelected: (_) => provider.applyFilter(label),
        );
      },
    );
  }
}
