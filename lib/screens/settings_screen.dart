import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:gym/screens/about_screen.dart';
import 'package:gym/services/backup_service.dart';
import 'package:gym/theme/app_theme.dart';
import 'package:gym/widgets/gym_icons.dart';
import 'package:gym/widgets/gym_ui.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final BackupService _backupService = BackupService();
  String? _lastBackupDate;

  @override
  void initState() {
    super.initState();
    _loadBackupInfo();
  }

  Future<void> _loadBackupInfo() async {
    final prefs = await SharedPreferences.getInstance();
    final dateStr = prefs.getString('last_backup_date');
    if (dateStr != null && mounted) {
      setState(() {
        _lastBackupDate =
            DateFormat('MMM d, yyyy h:mm a').format(DateTime.parse(dateStr));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const GymSectionHeader(title: 'Data & backup'),
          const SizedBox(height: 10),
          GymCard(
            child: Column(
              children: [
                ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  leading: const GymIcon(
                    GymIconName.cloudUpload,
                    color: AppColors.obsidian,
                    size: 20,
                  ),
                  title: Text(
                    'Back up database',
                    style: AppTheme.bodyStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    _lastBackupDate != null
                        ? 'Last backup: $_lastBackupDate'
                        : 'Never backed up',
                    style: AppTheme.bodyStyle(
                      fontSize: 12,
                      color: AppColors.slate,
                    ),
                  ),
                  trailing: const GymIcon(
                    GymIconName.chevronRight,
                    size: 18,
                    color: AppColors.slateLight,
                  ),
                  onTap: () async {
                    await _backupService.createBackup(context);
                    _loadBackupInfo();
                  },
                ),
                const Divider(),
                ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  leading: const GymIcon(
                    GymIconName.restore,
                    color: AppColors.obsidian,
                    size: 20,
                  ),
                  title: Text(
                    'Restore database',
                    style: AppTheme.bodyStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    'Import a saved .db backup file',
                    style: AppTheme.bodyStyle(
                      fontSize: 12,
                      color: AppColors.slate,
                    ),
                  ),
                  trailing: const GymIcon(
                    GymIconName.chevronRight,
                    size: 18,
                    color: AppColors.slateLight,
                  ),
                  onTap: () => _backupService.restoreBackup(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const GymSectionHeader(title: 'Application'),
          const SizedBox(height: 10),
          GymCard(
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              leading: const GymIcon(
                GymIconName.info,
                color: AppColors.obsidian,
                size: 20,
              ),
              title: Text(
                "About Jay's Fitness",
                style: AppTheme.bodyStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                'App version and developer details',
                style: AppTheme.bodyStyle(
                  fontSize: 12,
                  color: AppColors.slate,
                ),
              ),
              trailing: const GymIcon(
                GymIconName.chevronRight,
                size: 18,
                color: AppColors.slateLight,
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AboutScreen()),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
