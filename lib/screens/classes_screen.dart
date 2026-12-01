import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:gym/providers/class_provider.dart';
import 'package:gym/screens/add_class_screen.dart';
import 'package:gym/theme/app_theme.dart';
import 'package:gym/utils/app_refresher.dart';
import 'package:gym/widgets/gym_ui.dart';

class ClassesScreen extends StatefulWidget {
  const ClassesScreen({super.key});

  @override
  State<ClassesScreen> createState() => _ClassesScreenState();
}

class _ClassesScreenState extends State<ClassesScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Classes')),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: GymSearchBar(
              hintText: 'Search classes...',
              onChanged: (q) {
                Provider.of<ClassProvider>(context, listen: false)
                    .searchGymClasses(q.trim());
              },
            ),
          ),
          Expanded(
            child: Consumer<ClassProvider>(
              builder: (context, provider, _) {
                if (provider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                final classes = provider.classes;
                if (classes.isEmpty) {
                  return GymEmptyState(
                    icon: Icons.calendar_month_outlined,
                    title: 'No classes scheduled',
                    message:
                        'Schedule a recurring or one-off group class to see it here.',
                    actionLabel: 'Schedule class',
                    onAction: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AddClassScreen()),
                    ),
                  );
                }

                final grouped = <String, List<DetailedGymClass>>{};
                for (final c in classes) {
                  grouped.putIfAbsent(c.gymClass.className, () => []);
                  grouped[c.gymClass.className]!.add(c);
                }

                final sortedKeys = grouped.keys.toList()..sort();

                return RefreshIndicator(
                  color: AppColors.accent,
                  onRefresh: () => provider.fetchGymClasses(),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
                    itemCount: sortedKeys.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final className = sortedKeys[index];
                      final sessions = grouped[className]!
                        ..sort((a, b) => a.gymClass.scheduleTime
                            .compareTo(b.gymClass.scheduleTime));

                      DetailedGymClass? nextSession;
                      for (final s in sessions) {
                        if (s.gymClass.scheduleTime.isAfter(DateTime.now())) {
                          nextSession = s;
                          break;
                        }
                      }
                      nextSession ??= sessions.last;

                      return _classGroupCard(
                        context: context,
                        className: className,
                        sessions: sessions,
                        nextSession: nextSession,
                        provider: provider,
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
        label: const Text('Schedule class'),
        icon: const Icon(Icons.add_rounded),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddClassScreen()),
        ),
      ),
    );
  }

  Widget _classGroupCard({
    required BuildContext context,
    required String className,
    required List<DetailedGymClass> sessions,
    required DetailedGymClass nextSession,
    required ClassProvider provider,
  }) {
    return GymCard(
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          iconColor: AppColors.obsidian,
          collapsedIconColor: AppColors.slate,
          leading: GymAvatar(name: className, size: 44),
          title: Text(
            className,
            style: AppTheme.bodyStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 2),
              Text(
                '${sessions.length} ${sessions.length == 1 ? 'session' : 'sessions'}',
                style: AppTheme.bodyStyle(
                  fontSize: 12,
                  color: AppColors.slate,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Next: ${DateFormat('MMM d, h:mm a').format(nextSession.gymClass.scheduleTime)}',
                style: AppTheme.bodyStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.accent,
                  tabular: true,
                ),
              ),
            ],
          ),
          trailing: IconButton(
            icon: const Icon(Icons.delete_sweep_outlined,
                color: AppColors.danger, size: 20),
            tooltip: 'Delete all sessions',
            onPressed: () =>
                _confirmBatchDelete(context, provider, className, sessions),
          ),
          children: [
            const Divider(),
            _sessionList(context, provider, sessions),
          ],
        ),
      ),
    );
  }

  Widget _sessionList(
    BuildContext context,
    ClassProvider provider,
    List<DetailedGymClass> sessions,
  ) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 280),
      child: ListView.separated(
        physics: const ClampingScrollPhysics(),
        shrinkWrap: true,
        itemCount: sessions.length,
        separatorBuilder: (_, __) => const Divider(),
        itemBuilder: (_, i) {
          final s = sessions[i];
          final isPast = s.gymClass.scheduleTime.isBefore(DateTime.now());

          return ListTile(
            visualDensity: VisualDensity.compact,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
            leading: Icon(
              Icons.event_outlined,
              size: 18,
              color: isPast ? AppColors.slateLight : AppColors.accent,
            ),
            title: Text(
              DateFormat('EEE, MMM d  h:mm a').format(s.gymClass.scheduleTime),
              style: AppTheme.bodyStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isPast ? AppColors.slateLight : AppColors.obsidian,
                tabular: true,
              ).copyWith(
                decoration: isPast ? TextDecoration.lineThrough : null,
              ),
            ),
            subtitle: Text(
              s.trainerFullName,
              style: AppTheme.bodyStyle(fontSize: 12, color: AppColors.slate),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit_outlined,
                      size: 18, color: AppColors.slate),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AddClassScreen(gymClass: s.gymClass),
                      ),
                    );
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded,
                      size: 18, color: AppColors.danger),
                  onPressed: () => _confirmDeleteSingle(context, provider, s),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _confirmBatchDelete(
    BuildContext context,
    ClassProvider provider,
    String className,
    List<DetailedGymClass> sessions,
  ) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Delete all sessions?'),
        content: Text(
          'Delete all ${sessions.length} scheduled sessions for "$className"?',
        ),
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
              Navigator.pop(dialogCtx);
              await provider.deleteBatchGymClasses(
                sessions.map((s) => s.gymClass.classId).toList(),
              );
              if (context.mounted) await AppRefresher.refreshAll(context);
            },
            child: const Text('Delete all'),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteSingle(
    BuildContext context,
    ClassProvider provider,
    DetailedGymClass session,
  ) {
    final date =
        DateFormat('MMM d, h:mm a').format(session.gymClass.scheduleTime);

    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Delete session?'),
        content: Text('Remove the session scheduled for $date?'),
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
              Navigator.pop(dialogCtx);
              await provider.deleteGymClass(session.gymClass.classId);
              if (context.mounted) await AppRefresher.refreshAll(context);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
