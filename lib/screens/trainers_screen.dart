import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gym/models/trainer.dart';
import 'package:gym/providers/trainer_provider.dart';
import 'package:gym/screens/add_trainer_screen.dart';
import 'package:gym/theme/app_theme.dart';
import 'package:gym/utils/app_refresher.dart';
import 'package:gym/widgets/gym_ui.dart';

class TrainersScreen extends StatefulWidget {
  const TrainersScreen({super.key});

  @override
  State<TrainersScreen> createState() => _TrainersScreenState();
}

class _TrainersScreenState extends State<TrainersScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Trainers')),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: GymSearchBar(
              hintText: 'Search trainers by name...',
              onChanged: (query) {
                Provider.of<TrainerProvider>(context, listen: false)
                    .searchTrainers(query);
              },
            ),
          ),
          Expanded(
            child: Consumer<TrainerProvider>(
              builder: (context, trainerProvider, _) {
                if (trainerProvider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (trainerProvider.trainers.isEmpty) {
                  return GymEmptyState(
                    icon: Icons.sports_outlined,
                    title: 'No trainers yet',
                    message:
                        'Add your trainers to assign them to classes and personal training.',
                    actionLabel: 'Add trainer',
                    onAction: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const AddTrainerScreen()),
                    ),
                  );
                }

                return RefreshIndicator(
                  color: AppColors.accent,
                  onRefresh: () => trainerProvider.fetchTrainers(),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
                    itemCount: trainerProvider.trainers.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      return _trainerCard(
                        context,
                        trainerProvider,
                        trainerProvider.trainers[index],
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
        label: const Text('New trainer'),
        icon: const Icon(Icons.add_rounded),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddTrainerScreen()),
        ),
      ),
    );
  }

  Widget _trainerCard(
    BuildContext context,
    TrainerProvider provider,
    Trainer trainer,
  ) {
    final fullName = '${trainer.firstName} ${trainer.lastName}';

    return GymCard(
      padding: const EdgeInsets.all(14),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AddTrainerScreen(trainer: trainer),
          ),
        );
      },
      child: Row(
        children: [
          GymAvatar(
            name: fullName,
            size: 46,
            backgroundColor: AppColors.surfaceMuted,
            textColor: AppColors.obsidian,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fullName,
                  style: AppTheme.bodyStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (trainer.email != null && trainer.email!.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    trainer.email!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.bodyStyle(
                      fontSize: 13,
                      color: AppColors.slate,
                    ),
                  ),
                ],
                if (trainer.phoneNumber != null &&
                    trainer.phoneNumber!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    trainer.phoneNumber!,
                    style: AppTheme.bodyStyle(
                      fontSize: 12,
                      color: AppColors.slateLight,
                      tabular: true,
                    ),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded,
                color: AppColors.danger, size: 20),
            tooltip: 'Delete trainer',
            onPressed: () => _confirmDelete(context, provider, trainer),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(
    BuildContext context,
    TrainerProvider provider,
    Trainer trainer,
  ) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Delete trainer?'),
        content: Text(
          'Delete ${trainer.firstName} ${trainer.lastName}? This cannot be undone and will unassign them from classes.',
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
              provider.deleteTrainer(trainer.trainerId);
              Navigator.pop(dialogCtx);
              if (context.mounted) {
                await AppRefresher.refreshAll(context);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${trainer.firstName} deleted.')),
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
