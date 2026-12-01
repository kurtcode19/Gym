import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:gym/theme/app_theme.dart';
import 'package:gym/widgets/gym_icons.dart';
import 'package:gym/widgets/gym_ui.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  String _version = '1.0.0';

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    final info = await PackageInfo.fromPlatform();
    if (!mounted) return;
    setState(() => _version = '${info.version}+${info.buildNumber}');
  }

  Future<void> _launchURL(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open $url')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          GymCard(
            padding: const EdgeInsets.all(22),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.obsidian,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const GymIcon(
                    GymIconName.barbell,
                    size: 26,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Jay's Fitness",
                        style: AppTheme.displayStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Gym Management System',
                        style: AppTheme.bodyStyle(
                          fontSize: 13,
                          color: AppColors.slate,
                        ),
                      ),
                      const SizedBox(height: 6),
                      GymStatusBadge(
                        label: 'Version $_version',
                        foreground: AppColors.accent,
                        background: AppColors.accentSoft,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GymCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Overview',
                  style: AppTheme.displayStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Built to streamline daily gym operations including memberships, trainers, personal training packages, class schedules, retail inventory, payments, and floor attendance.',
                  style: AppTheme.bodyStyle(
                    fontSize: 14,
                    color: AppColors.slate,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GymCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Developer & support',
                        style: AppTheme.displayStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Kurt Lynand Mier, Software Developer',
                        style: AppTheme.bodyStyle(
                          fontSize: 14,
                          color: AppColors.slate,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: const GymIcon(GymIconName.mail,
                      color: AppColors.obsidian, size: 20),
                  title: Text(
                    'Email developer',
                    style: AppTheme.bodyStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    'kurtmier123@gmail.com',
                    style: AppTheme.bodyStyle(
                      fontSize: 12,
                      color: AppColors.slate,
                    ),
                  ),
                  trailing: const GymIcon(GymIconName.chevronRight,
                      size: 18, color: AppColors.slateLight),
                  onTap: () => _launchURL('mailto:kurtmier123@gmail.com'),
                ),
                const Divider(),
                ListTile(
                  leading: const GymIcon(GymIconName.bug,
                      color: AppColors.obsidian, size: 20),
                  title: Text(
                    'Report an issue',
                    style: AppTheme.bodyStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    'GitHub repository',
                    style: AppTheme.bodyStyle(
                      fontSize: 12,
                      color: AppColors.slate,
                    ),
                  ),
                  trailing: const GymIcon(GymIconName.chevronRight,
                      size: 18, color: AppColors.slateLight),
                  onTap: () => _launchURL('https://github.com/kurtcode19/Gym.git'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GymCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Built with',
                  style: AppTheme.displayStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Flutter, Provider, sqflite, fl_chart, table_calendar, and open-source packages.',
                  style: AppTheme.bodyStyle(
                    fontSize: 13,
                    color: AppColors.slate,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
