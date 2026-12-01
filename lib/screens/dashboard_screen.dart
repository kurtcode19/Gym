import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

// Providers
import 'package:gym/providers/attendance_provider.dart';
import 'package:gym/providers/class_provider.dart';
import 'package:gym/providers/customer_provider.dart';
import 'package:gym/providers/equipment_provider.dart';
import 'package:gym/providers/membership_plan_provider.dart';
import 'package:gym/providers/membership_provider.dart';
import 'package:gym/providers/payment_provider.dart';
import 'package:gym/providers/product_provider.dart';
import 'package:gym/providers/sale_provider.dart';
import 'package:gym/providers/trainer_provider.dart';
import 'package:gym/auth/auth_provider.dart';

// Services & Screens
import 'package:gym/screens/add_membership_screen.dart';
import 'package:gym/screens/settings_screen.dart';
import 'package:gym/services/backup_service.dart';
import 'package:gym/theme/app_theme.dart';
import 'package:gym/widgets/gym_icons.dart';
import 'package:gym/widgets/gym_ui.dart';

class DashboardScreen extends StatefulWidget {
  final ValueChanged<int>? onSwitchTab;

  const DashboardScreen({super.key, this.onSwitchTab});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Timer? _autoRefreshTimer;
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkBackupReminder();
      _refreshData();
      _startAutoRefresh();
    });
  }

  void _startAutoRefresh() {
    _autoRefreshTimer =
        Timer.periodic(const Duration(seconds: 30), (_) => _refreshData());
  }

  @override
  void dispose() {
    _autoRefreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _checkBackupReminder() async {
    final backupService = BackupService();
    if (await backupService.needsBackup()) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Your database has not been backed up recently.'),
          backgroundColor: AppColors.warning,
          duration: const Duration(seconds: 8),
          action: SnackBarAction(
            label: 'Back up',
            textColor: Colors.white,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
        ),
      );
    }
  }

  Future<void> _refreshData() async {
    if (!mounted) return;
    setState(() => _isRefreshing = true);

    await Future.wait([
      Provider.of<CustomerProvider>(context, listen: false).fetchCustomers(),
      Provider.of<MembershipProvider>(context, listen: false).fetchMemberships(),
      Provider.of<MembershipPlanProvider>(context, listen: false)
          .fetchMembershipPlans(),
      Provider.of<AttendanceProvider>(context, listen: false)
          .fetchAttendanceRecords(),
      Provider.of<SaleProvider>(context, listen: false).fetchSales(),
      Provider.of<PaymentProvider>(context, listen: false).fetchPayments(),
      Provider.of<ClassProvider>(context, listen: false).fetchGymClasses(),
      Provider.of<TrainerProvider>(context, listen: false).fetchTrainers(),
      Provider.of<ProductProvider>(context, listen: false).fetchProducts(),
      Provider.of<EquipmentProvider>(context, listen: false).fetchEquipment(),
    ]);

    if (!mounted) return;
    setState(() => _isRefreshing = false);
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  void _navigateOrSwitch(BuildContext context, int tabIndex, String route) {
    if (widget.onSwitchTab != null) {
      widget.onSwitchTab!(tabIndex);
    } else {
      Navigator.pushNamed(context, route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final membershipProvider = Provider.of<MembershipProvider>(context);
    final attendanceProvider = Provider.of<AttendanceProvider>(context);
    final classProvider = Provider.of<ClassProvider>(context);
    final saleProvider = Provider.of<SaleProvider>(context);
    final paymentProvider = Provider.of<PaymentProvider>(context);

    final today = DateTime.now();

    final activeMembers = membershipProvider.memberships
        .where((m) =>
            m.membership.status == 'Active' &&
            m.membership.endDate.isAfter(today))
        .length;

    final expiringSoon = membershipProvider.memberships
        .where((m) => m.membership.isExpiringSoon)
        .toList()
      ..sort((a, b) => a.membership.endDate.compareTo(b.membership.endDate));

    final todaySales = saleProvider.sales
        .where((s) => _isSameDay(s.sale.saleDate, today))
        .fold(0.0, (sum, s) => sum + s.sale.totalAmount);

    final todayPayments = paymentProvider.payments
        .where((p) => _isSameDay(p.payment.paymentDate, today))
        .fold(0.0, (sum, p) => sum + p.payment.amount);

    final todayAttendance = attendanceProvider.attendanceRecords
        .where((a) => _isSameDay(a.attendance.checkinTime, today))
        .length;

    final todayWalkInRevenue = attendanceProvider.attendanceRecords
        .where((a) =>
            a.attendance.amountPaid > 0 &&
            _isSameDay(a.attendance.date, today))
        .fold(0.0, (sum, a) => sum + a.attendance.amountPaid);

    final todayClasses = classProvider.classes
        .where((c) => _isSameDay(c.gymClass.scheduleTime, today))
        .length;

    final totalRevenue = todaySales + todayPayments + todayWalkInRevenue;
    final activeOnFloor = attendanceProvider.activeCheckIns;

    final currency = NumberFormat.currency(locale: 'en_PH', symbol: '₱');
    final compact = NumberFormat.currency(
      locale: 'en_PH',
      symbol: '₱',
      decimalDigits: 0,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.canvas,
        body: RefreshIndicator(
          color: AppColors.accent,
          onRefresh: _refreshData,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              // SCULPTED MATTE GRAPHITE ARCHITECTURAL HEADER + OVERLAPPING METRIC DOCK
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: AppColors.obsidian,
                      borderRadius: BorderRadius.vertical(
                        bottom: Radius.circular(28),
                      ),
                    ),
                    child: SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(22, 14, 16, 56),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Top Club Bar
                            Row(
                              children: [
                                Container(
                                  width: 34,
                                  height: 34,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: AppColors.accentBright
                                          .withValues(alpha: 0.45),
                                      width: 1,
                                    ),
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                  child: const GymIcon(
                                    GymIconName.barbell,
                                    size: 18,
                                    color: AppColors.accentBright,
                                    strokeWidth: 1.8,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            "Jay's Fitness",
                                            style: AppTheme.displayStyle(
                                              fontSize: 17,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white,
                                            ),
                                          ),
                                          if (_isRefreshing) ...[
                                            const SizedBox(width: 8),
                                            const SizedBox(
                                              width: 11,
                                              height: 11,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 1.5,
                                                color: AppColors.accentBright,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                      Text(
                                        DateFormat('EEEE, MMM d').format(today),
                                        style: AppTheme.bodyStyle(
                                          fontSize: 12,
                                          color: const Color(0xFF9EA4AC),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const GymIcon(
                                    GymIconName.settings,
                                    size: 19,
                                    color: Color(0xFFD0D4DA),
                                  ),
                                  tooltip: 'Settings',
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => const SettingsScreen(),
                                      ),
                                    );
                                  },
                                ),
                                IconButton(
                                  icon: const GymIcon(
                                    GymIconName.lock,
                                    size: 18,
                                    color: Color(0xFF9EA4AC),
                                  ),
                                  tooltip: 'Lock desk',
                                  onPressed: () {
                                    Provider.of<AuthProvider>(context,
                                            listen: false)
                                        .logout();
                                  },
                                ),
                              ],
                            ),

                            const SizedBox(height: 26),

                            // Revenue Display
                            InkWell(
                              onTap: () => _navigateOrSwitch(
                                  context, 3, '/finance_report'),
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Collected today',
                                        style: AppTheme.bodyStyle(
                                          fontSize: 12.5,
                                          color: const Color(0xFF9EA4AC),
                                        ),
                                      ),
                                      Text(
                                        'Full report',
                                        style: AppTheme.bodyStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.accentBright,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    currency.format(totalRevenue),
                                    style: AppTheme.displayStyle(
                                      fontSize: 38,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                      letterSpacing: -1.1,
                                      tabular: true,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 20),
                            Container(
                              height: 1,
                              color: AppColors.borderDark,
                            ),
                            const SizedBox(height: 16),

                            // 3-Column Dark Ledger Breakdown
                            Row(
                              children: [
                                _darkLedgerColumn(
                                    'Sales', compact.format(todaySales)),
                                Container(
                                  width: 1,
                                  height: 26,
                                  color: AppColors.borderDark,
                                ),
                                _darkLedgerColumn(
                                    'Dues', compact.format(todayPayments)),
                                Container(
                                  width: 1,
                                  height: 26,
                                  color: AppColors.borderDark,
                                ),
                                _darkLedgerColumn('Walk-ins',
                                    compact.format(todayWalkInRevenue)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Overlapping White Floating Metric Dock
                  Positioned(
                    left: 20,
                    right: 20,
                    bottom: -36,
                    child: GymCard(
                      radius: AppRadius.lg,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Row(
                        children: [
                          _metricCell(
                            value: '$activeMembers',
                            label: 'Active members',
                            onTap: () =>
                                _navigateOrSwitch(context, 1, '/memberships'),
                          ),
                          Container(
                              width: 1, height: 30, color: AppColors.border),
                          _metricCell(
                            value: '$todayAttendance',
                            label: 'Check-ins',
                            onTap: () =>
                                _navigateOrSwitch(context, 2, '/attendance'),
                          ),
                          Container(
                              width: 1, height: 30, color: AppColors.border),
                          _metricCell(
                            value: '$todayClasses',
                            label: 'Classes today',
                            onTap: () =>
                                Navigator.pushNamed(context, '/classes'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 54),

              // FRONT-DESK ACTIONS
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: () =>
                            _navigateOrSwitch(context, 2, '/attendance'),
                        icon: const GymIcon(
                          GymIconName.checkIn,
                          size: 18,
                          color: AppColors.accentBright,
                        ),
                        label: const Text('Check in visitor'),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _secondaryAction(
                            icon: GymIconName.userPlus,
                            label: 'Member',
                            onTap: () => Navigator.pushNamed(
                                context, '/add_membership'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _secondaryAction(
                            icon: GymIconName.bagPlus,
                            label: 'Sale',
                            onTap: () =>
                                Navigator.pushNamed(context, '/add_sale'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _secondaryAction(
                            icon: GymIconName.calendarCheck,
                            label: 'Book class',
                            onTap: () => Navigator.pushNamed(
                                context, '/add_class_booking'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // ON THE FLOOR
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: GymSectionHeader(
                  title: 'On the floor',
                  trailing: TextButton(
                    onPressed: () =>
                        _navigateOrSwitch(context, 2, '/attendance'),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, 28),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      activeOnFloor.isEmpty
                          ? 'Open floor'
                          : '${activeOnFloor.length} checked in',
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child:
                    _buildFloorCard(context, activeOnFloor, attendanceProvider),
              ),

              // EXPIRING SOON
              if (expiringSoon.isNotEmpty) ...[
                const SizedBox(height: 28),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: GymSectionHeader(
                    title: 'Expiring soon',
                    trailing: GymStatusBadge(
                      label: '${expiringSoon.length} due',
                      foreground: AppColors.warning,
                      background: AppColors.warningSoft,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _buildExpiringSoonCard(
                      context, expiringSoon.take(4).toList()),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _darkLedgerColumn(String label, String value) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppTheme.bodyStyle(
                fontSize: 11.5,
                color: const Color(0xFF9EA4AC),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.displayStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                tabular: true,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _secondaryAction({
    required GymIconName icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GymCard(
      radius: AppRadius.md,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 11),
      onTap: onTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          GymIcon(icon, size: 16, color: AppColors.accent),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.bodyStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.obsidian,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _metricCell({
    required String value,
    required String label,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          children: [
            Text(
              value,
              style: AppTheme.displayStyle(
                fontSize: 21,
                fontWeight: FontWeight.w700,
                color: AppColors.obsidian,
                tabular: true,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.bodyStyle(
                fontSize: 11.5,
                color: AppColors.slate,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFloorCard(
    BuildContext context,
    List<dynamic> activeOnFloor,
    AttendanceProvider attendanceProvider,
  ) {
    if (activeOnFloor.isEmpty) {
      return GymCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        onTap: () => _navigateOrSwitch(context, 2, '/attendance'),
        child: Row(
          children: [
            const GymIcon(
              GymIconName.floor,
              size: 19,
              color: AppColors.accent,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                'No one is checked in right now.',
                style: AppTheme.bodyStyle(
                  fontSize: 14,
                  color: AppColors.slate,
                ),
              ),
            ),
            const GymIcon(
              GymIconName.chevronRight,
              size: 18,
              color: AppColors.slateLight,
            ),
          ],
        ),
      );
    }

    final visible = activeOnFloor.take(5).toList();
    return GymCard(
      child: Column(
        children: List.generate(visible.length, (i) {
          final item = visible[i];
          final att = item.attendance;
          final fullName = '${item.customerFirstName} ${item.customerLastName}';
          final duration = DateTime.now().difference(att.checkinTime);
          final durationStr = duration.inHours > 0
              ? '${duration.inHours}h ${duration.inMinutes % 60}m'
              : '${duration.inMinutes}m';

          return Column(
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                child: Row(
                  children: [
                    GymAvatar(
                      name: fullName,
                      size: 36,
                      backgroundColor: att.type == 'Walk-In'
                          ? AppColors.warningSoft
                          : AppColors.accentSoft,
                      textColor: att.type == 'Walk-In'
                          ? AppColors.warning
                          : AppColors.accent,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            fullName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.bodyStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '${att.type}, $durationStr',
                            style: AppTheme.bodyStyle(
                              fontSize: 12,
                              color: AppColors.slate,
                              tabular: true,
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () =>
                          attendanceProvider.checkOut(att.attendanceId),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.danger,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        minimumSize: const Size(0, 34),
                      ),
                      child: const Text('Check out'),
                    ),
                  ],
                ),
              ),
              if (i < visible.length - 1) const Divider(),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildExpiringSoonCard(
    BuildContext context,
    List<dynamic> expiring,
  ) {
    return GymCard(
      child: Column(
        children: List.generate(expiring.length, (i) {
          final d = expiring[i];
          final m = d.membership;
          final daysLeft = m.endDate.difference(DateTime.now()).inDays;
          final dueLabel = daysLeft <= 0
              ? 'Ends today'
              : daysLeft == 1
                  ? '1 day left'
                  : '$daysLeft days left';

          return Column(
            children: [
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          AddMembershipScreen(membership: m, isRenewal: true),
                    ),
                  );
                },
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${d.customerFirstName} ${d.customerLastName}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.bodyStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              d.planName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.bodyStyle(
                                fontSize: 12,
                                color: AppColors.slate,
                              ),
                            ),
                          ],
                        ),
                      ),
                      GymStatusBadge(
                        label: dueLabel,
                        foreground: AppColors.warning,
                        background: AppColors.warningSoft,
                      ),
                    ],
                  ),
                ),
              ),
              if (i < expiring.length - 1) const Divider(),
            ],
          );
        }),
      ),
    );
  }
}
