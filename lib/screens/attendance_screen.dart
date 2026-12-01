import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:gym/models/attendance.dart';
import 'package:gym/providers/attendance_provider.dart';
import 'package:gym/providers/customer_provider.dart';
import 'package:gym/providers/membership_provider.dart';
import 'package:gym/theme/app_theme.dart';
import 'package:gym/widgets/gym_ui.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final GlobalKey<FormBuilderState> _checkInFormKey =
      GlobalKey<FormBuilderState>();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AttendanceProvider>(context, listen: false)
          .fetchAttendanceRecords();
      Provider.of<MembershipProvider>(context, listen: false)
          .fetchMemberships();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _onCustomerSelected(String? customerId) {
    if (customerId == null) return;

    final membershipProvider =
        Provider.of<MembershipProvider>(context, listen: false);

    final hasActive = membershipProvider.memberships.any((m) =>
        m.membership.customerId == customerId &&
        m.membership.status.toLowerCase() == 'active' &&
        m.membership.endDate.isAfter(DateTime.now()));

    if (hasActive) {
      _checkInFormKey.currentState?.fields['type']?.didChange('Member');
      _checkInFormKey.currentState?.fields['amount_paid']?.didChange('0.00');
    } else {
      _checkInFormKey.currentState?.fields['type']?.didChange('Walk-In');
      _checkInFormKey.currentState?.fields['amount_paid']?.didChange('15.00');
    }
  }

  void _showCheckInModal(BuildContext context) {
    final customerProvider =
        Provider.of<CustomerProvider>(context, listen: false);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetCtx) {
        final bottomInset = MediaQuery.of(sheetCtx).viewInsets.bottom;
        return Padding(
          padding: EdgeInsets.fromLTRB(20, 16, 20, bottomInset + 24),
          child: SingleChildScrollView(
            child: FormBuilder(
              key: _checkInFormKey,
              initialValue: const {
                'type': 'Member',
                'amount_paid': '0.00',
                'facility_used': 'Gym',
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Check in visitor',
                    style: AppTheme.displayStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Select a member or record a walk-in entry.',
                    style: AppTheme.bodyStyle(
                      fontSize: 13,
                      color: AppColors.slate,
                    ),
                  ),
                  const SizedBox(height: 20),
                  FormBuilderDropdown<String>(
                    name: 'member_id',
                    decoration: const InputDecoration(
                      labelText: 'Customer',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                    validator: (val) => val == null ? 'Select a customer' : null,
                    items: customerProvider.customers
                        .map((c) => DropdownMenuItem(
                              value: c.customerId,
                              child: Text('${c.firstName} ${c.lastName}'),
                            ))
                        .toList(),
                    onChanged: _onCustomerSelected,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: FormBuilderDropdown<String>(
                          name: 'type',
                          decoration: const InputDecoration(
                            labelText: 'Visit type',
                          ),
                          items: const ['Member', 'Walk-In', 'Guest']
                              .map((t) =>
                                  DropdownMenuItem(value: t, child: Text(t)))
                              .toList(),
                          onChanged: (val) {
                            if (val == 'Walk-In') {
                              _checkInFormKey
                                  .currentState?.fields['amount_paid']
                                  ?.didChange('15.00');
                            } else if (val == 'Member') {
                              _checkInFormKey
                                  .currentState?.fields['amount_paid']
                                  ?.didChange('0.00');
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FormBuilderTextField(
                          name: 'amount_paid',
                          decoration: const InputDecoration(
                            labelText: 'Amount paid',
                            prefixText: '₱ ',
                          ),
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  FormBuilderTextField(
                    name: 'facility_used',
                    decoration: const InputDecoration(
                      labelText: 'Facility',
                      prefixIcon: Icon(Icons.fitness_center_outlined),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(sheetCtx),
                          child: const Text('Cancel'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton(
                          onPressed: () async {
                            if (_checkInFormKey.currentState
                                    ?.saveAndValidate() ??
                                false) {
                              final data = _checkInFormKey.currentState!.value;
                              final newAttendance = Attendance(
                                attendanceId: const Uuid().v4(),
                                memberId: data['member_id'],
                                checkinTime: DateTime.now(),
                                checkoutTime: null,
                                type: data['type'],
                                amountPaid: double.tryParse(
                                        data['amount_paid'].toString()) ??
                                    0.0,
                                facilityUsed: data['facility_used'],
                              );

                              await Provider.of<AttendanceProvider>(context,
                                      listen: false)
                                  .addAttendance(newAttendance);

                              if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                            }
                          },
                          child: const Text('Check in'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _confirmClearHistory(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear attendance history?'),
        content: const Text(
          'Past attendance records will be deleted. People currently checked in will remain active.',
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
              Provider.of<AttendanceProvider>(context, listen: false)
                  .clearHistory();
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Attendance history cleared.')),
              );
            },
            child: const Text('Clear history'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final attendanceProvider = Provider.of<AttendanceProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep_outlined,
                color: AppColors.danger),
            tooltip: 'Clear history',
            onPressed: () => _confirmClearHistory(context),
          ),
          const SizedBox(width: 4),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: 'On floor (${attendanceProvider.activeCheckIns.length})'),
            const Tab(text: 'History'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCheckInModal(context),
        icon: const Icon(Icons.login_rounded),
        label: const Text('Check in'),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildList(context, attendanceProvider.activeCheckIns, true),
          _buildList(context, attendanceProvider.historyCheckIns, false),
        ],
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    List<DetailedAttendance> list,
    bool isActive,
  ) {
    if (list.isEmpty) {
      return GymEmptyState(
        icon: isActive ? Icons.how_to_reg_outlined : Icons.history_rounded,
        title: isActive ? 'No one checked in' : 'No attendance history',
        message: isActive
            ? 'Tap Check in to log a member or walk-in arrival.'
            : 'Completed visits will appear here after check-out.',
        actionLabel: isActive ? 'Check in' : null,
        onAction: isActive ? () => _showCheckInModal(context) : null,
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
      itemCount: list.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (ctx, i) {
        final item = list[i];
        final att = item.attendance;
        final fullName = '${item.customerFirstName} ${item.customerLastName}';
        final duration =
            (att.checkoutTime ?? DateTime.now()).difference(att.checkinTime);
        final durationStr = '${duration.inHours}h ${duration.inMinutes % 60}m';

        return GymCard(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              GymAvatar(
                name: fullName,
                size: 44,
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
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        GymStatusBadge.forStatus(att.type),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'In ${DateFormat('h:mm a').format(att.checkinTime)}   $durationStr',
                      style: AppTheme.bodyStyle(
                        fontSize: 12,
                        color: AppColors.slate,
                        tabular: true,
                      ),
                    ),
                    if (att.amountPaid > 0) ...[
                      const SizedBox(height: 3),
                      Text(
                        'Paid ₱${att.amountPaid.toStringAsFixed(2)}',
                        style: AppTheme.bodyStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.positive,
                          tabular: true,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              if (isActive)
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    backgroundColor: AppColors.dangerSoft,
                    side: BorderSide(
                        color: AppColors.danger.withValues(alpha: 0.25)),
                    minimumSize: const Size(0, 38),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                  onPressed: () =>
                      Provider.of<AttendanceProvider>(context, listen: false)
                          .checkOut(att.attendanceId),
                  child: const Text('Check out'),
                )
              else
                Text(
                  DateFormat('MMM d').format(att.date),
                  style: AppTheme.bodyStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.slate,
                    tabular: true,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
