import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:gym/models/pt_session.dart';
import 'package:gym/providers/pt_provider.dart';
import 'package:gym/screens/add_pt_session_screen.dart';
import 'package:gym/theme/app_theme.dart';
import 'package:gym/widgets/gym_ui.dart';

class PTSessionsScreen extends StatefulWidget {
  const PTSessionsScreen({super.key});

  @override
  State<PTSessionsScreen> createState() => _PTSessionsScreenState();
}

class _PTSessionsScreenState extends State<PTSessionsScreen> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PT sessions')),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: GymSearchBar(
              hintText: 'Search by client or trainer...',
              onChanged: (value) => setState(() => query = value.toLowerCase()),
            ),
          ),
          Expanded(
            child: Consumer<PTProvider>(
              builder: (context, provider, _) {
                if (provider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                final filtered = provider.sessions.where((s) {
                  if (query.isEmpty) return true;
                  return s.customerName.toLowerCase().contains(query) ||
                      s.trainerName.toLowerCase().contains(query);
                }).toList();

                if (filtered.isEmpty) {
                  return GymEmptyState(
                    icon: Icons.fitness_center_outlined,
                    title: 'No PT sessions',
                    message:
                        'Book a 1-on-1 personal training session to track attendance and billing.',
                    actionLabel: 'Book session',
                    onAction: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AddPTSessionScreen(),
                      ),
                    ),
                  );
                }

                return RefreshIndicator(
                  color: AppColors.accent,
                  onRefresh: () => provider.fetchSessions(),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = filtered[index];
                      return _sessionCard(
                          context, provider, item, item.session);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddPTSessionScreen()),
        ),
        label: const Text('Book session'),
        icon: const Icon(Icons.add_rounded),
      ),
    );
  }

  Widget _sessionCard(
    BuildContext context,
    PTProvider provider,
    DetailedPTSession item,
    PTSession session,
  ) {
    final isPackage = session.packageId != null;
    final badge = isPackage
        ? const GymStatusBadge(
            label: 'Package',
            foreground: AppColors.accent,
            background: AppColors.accentSoft,
          )
        : GymStatusBadge.forStatus(session.isPaid ? 'Paid' : 'Unpaid');

    return GestureDetector(
      onLongPress: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AddPTSessionScreen(
              preselectedCustomerId: session.customerId,
              preselectedTrainerId: session.trainerId,
              preselectedPackageId: session.packageId,
            ),
          ),
        );
      },
      child: GymCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GymAvatar(name: item.customerName, size: 44),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.customerName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.bodyStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Trainer: ${item.trainerName}',
                    style: AppTheme.bodyStyle(
                      fontSize: 13,
                      color: AppColors.slate,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat('MMM d, h:mm a').format(session.startTime),
                    style: AppTheme.bodyStyle(
                      fontSize: 12,
                      color: AppColors.slateLight,
                      tabular: true,
                    ),
                  ),
                  const SizedBox(height: 8),
                  badge,
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (!isPackage)
                  Text(
                    NumberFormat.currency(locale: 'en_PH', symbol: '₱')
                        .format(session.cost),
                    style: AppTheme.displayStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      tabular: true,
                    ),
                  ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert_rounded,
                      size: 20, color: AppColors.slate),
                  padding: EdgeInsets.zero,
                  onSelected: (value) {
                    if (value == 'edit') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AddPTSessionScreen(
                            preselectedCustomerId: session.customerId,
                            preselectedTrainerId: session.trainerId,
                            preselectedPackageId: session.packageId,
                          ),
                        ),
                      );
                    } else if (value == 'delete') {
                      _confirmDelete(context, provider, session);
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined, size: 18),
                          SizedBox(width: 10),
                          Text('Edit session'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline_rounded,
                              size: 18, color: AppColors.danger),
                          SizedBox(width: 10),
                          Text('Delete session',
                              style: TextStyle(color: AppColors.danger)),
                        ],
                      ),
                    ),
                  ],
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
    PTProvider provider,
    PTSession session,
  ) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Delete session?'),
        content: const Text('This session record will be permanently removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              await provider.deleteSession(session);
              if (context.mounted) {
                Navigator.pop(dialogCtx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Session deleted.')),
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
