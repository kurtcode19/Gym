import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:gym/models/equipment.dart';
import 'package:gym/providers/equipment_provider.dart';
import 'package:gym/screens/add_equipment_screen.dart';
import 'package:gym/theme/app_theme.dart';
import 'package:gym/widgets/gym_icons.dart';
import 'package:gym/widgets/gym_ui.dart';

class EquipmentScreen extends StatelessWidget {
  const EquipmentScreen({super.key});

  GymStatusBadge _conditionBadge(String? condition) {
    final label = condition ?? 'Unknown';
    switch (label.toLowerCase()) {
      case 'new':
        return GymStatusBadge(
          label: label,
          foreground: AppColors.accent,
          background: AppColors.accentSoft,
        );
      case 'good':
        return GymStatusBadge(
          label: label,
          foreground: AppColors.positive,
          background: AppColors.positiveSoft,
        );
      case 'fair':
      case 'needs repair':
        return GymStatusBadge(
          label: label,
          foreground: AppColors.warning,
          background: AppColors.warningSoft,
        );
      case 'out of service':
        return GymStatusBadge(
          label: label,
          foreground: AppColors.danger,
          background: AppColors.dangerSoft,
        );
      default:
        return GymStatusBadge(
          label: label,
          foreground: AppColors.slate,
          background: AppColors.surfaceMuted,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Equipment')),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: GymSearchBar(
              hintText: 'Search equipment...',
              onChanged: (query) {
                Provider.of<EquipmentProvider>(context, listen: false)
                    .searchEquipment(query);
              },
            ),
          ),
          Expanded(
            child: Consumer<EquipmentProvider>(
              builder: (context, provider, _) {
                if (provider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (provider.equipmentList.isEmpty) {
                  return GymEmptyState(
                    gymIcon: GymIconName.wrench,
                    title: 'No equipment logged',
                    message:
                        'Add machines, racks, and gear to track purchase dates and maintenance condition.',
                    actionLabel: 'Add equipment',
                    onAction: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AddEquipmentScreen(),
                      ),
                    ),
                  );
                }

                return RefreshIndicator(
                  color: AppColors.accent,
                  onRefresh: () => provider.fetchEquipment(),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
                    itemCount: provider.equipmentList.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      return _equipmentCard(
                        context,
                        provider,
                        provider.equipmentList[index],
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
        label: const Text('New equipment'),
        icon: const GymIcon(GymIconName.plus, size: 18, color: Colors.white),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddEquipmentScreen()),
          );
        },
      ),
    );
  }

  Widget _equipmentCard(
    BuildContext context,
    EquipmentProvider provider,
    Equipment equipment,
  ) {
    return GymCard(
      padding: const EdgeInsets.all(14),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AddEquipmentScreen(equipment: equipment),
          ),
        );
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: GymIcon(
              GymIconName.barbell,
              color: AppColors.obsidian,
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  equipment.equipmentName,
                  style: AppTheme.bodyStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Purchased ${DateFormat('MMM d, yyyy').format(equipment.purchaseDate)}',
                  style: AppTheme.bodyStyle(
                    fontSize: 12,
                    color: AppColors.slate,
                    tabular: true,
                  ),
                ),
                const SizedBox(height: 8),
                _conditionBadge(equipment.condition),
              ],
            ),
          ),
          IconButton(
            icon: const GymIcon(
              GymIconName.trash,
              size: 18,
              color: AppColors.danger,
            ),
            tooltip: 'Delete equipment',
            onPressed: () => _confirmDelete(context, provider, equipment),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(
    BuildContext context,
    EquipmentProvider provider,
    Equipment equipment,
  ) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Delete equipment?'),
        content: Text('Remove "${equipment.equipmentName}" from inventory?'),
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
            onPressed: () {
              provider.deleteEquipment(equipment.equipmentId);
              Navigator.pop(dialogCtx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                    content: Text('${equipment.equipmentName} deleted.')),
              );
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
