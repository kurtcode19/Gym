import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:gym/providers/payment_provider.dart';
import 'package:gym/screens/add_payment_screen.dart';
import 'package:gym/theme/app_theme.dart';
import 'package:gym/widgets/gym_icons.dart';
import 'package:gym/widgets/gym_ui.dart';

class PaymentsScreen extends StatefulWidget {
  const PaymentsScreen({super.key});

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  bool _filtersExpanded = false;
  String _quickFilter = 'All';
  DateTimeRange? _dateRange;
  String? _paymentMethod;
  String? _paymentStatus;

  void _applyQuickFilter(String filter) {
    final now = DateTime.now();
    DateTime start;
    DateTime end;

    setState(() {
      _quickFilter = filter;
      if (filter == 'All') {
        _dateRange = null;
        return;
      }

      if (filter == 'Today') {
        start = DateTime(now.year, now.month, now.day);
        end = start.add(const Duration(hours: 23, minutes: 59));
      } else if (filter == 'This Week') {
        start = DateTime(now.year, now.month, now.day)
            .subtract(Duration(days: now.weekday - 1));
        end = start.add(const Duration(days: 6, hours: 23, minutes: 59));
      } else {
        start = DateTime(now.year, now.month, 1);
        end = DateTime(now.year, now.month + 1, 1)
            .subtract(const Duration(seconds: 1));
      }

      _dateRange = DateTimeRange(start: start, end: end);
    });
  }

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
      initialDateRange: _dateRange ??
          DateTimeRange(
              start: now.subtract(const Duration(days: 30)), end: now),
    );

    if (picked != null) {
      setState(() {
        _dateRange = picked;
        _quickFilter = 'Custom';
      });
    }
  }

  Future<void> _pickMethod() async {
    final method = await showDialog<String>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: const Text('Payment method'),
        children: [
          SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, null),
              child: const Text('Any')),
          SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, 'Cash'),
              child: const Text('Cash')),
          SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, 'Credit Card'),
              child: const Text('Credit Card')),
          SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, 'Debit Card'),
              child: const Text('Debit Card')),
          SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, 'Bank Transfer'),
              child: const Text('Bank Transfer')),
          SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, 'Check'),
              child: const Text('Check')),
        ],
      ),
    );

    setState(() {
      _paymentMethod = method;
      _quickFilter = 'Custom';
    });
  }

  Future<void> _pickStatus() async {
    final status = await showDialog<String>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: const Text('Payment status'),
        children: [
          SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, null),
              child: const Text('Any')),
          SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, 'Completed'),
              child: const Text('Completed')),
          SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, 'Pending'),
              child: const Text('Pending')),
          SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, 'Failed'),
              child: const Text('Failed')),
          SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, 'Refunded'),
              child: const Text('Refunded')),
        ],
      ),
    );

    setState(() {
      _paymentStatus = status;
      _quickFilter = 'Custom';
    });
  }

  bool _matchesFilters(DetailedPayment dp) {
    final p = dp.payment;
    if (_dateRange != null) {
      if (p.paymentDate.isBefore(_dateRange!.start) ||
          p.paymentDate.isAfter(_dateRange!.end)) {
        return false;
      }
    }
    if (_paymentMethod != null && p.method != _paymentMethod) return false;
    if (_paymentStatus != null &&
        p.status.toLowerCase() != _paymentStatus!.toLowerCase()) {
      return false;
    }
    return true;
  }

  GymStatusBadge _statusBadge(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return GymStatusBadge(
          label: status,
          foreground: AppColors.positive,
          background: AppColors.positiveSoft,
        );
      case 'failed':
        return GymStatusBadge(
          label: status,
          foreground: AppColors.danger,
          background: AppColors.dangerSoft,
        );
      case 'refunded':
      case 'pending':
        return GymStatusBadge(
          label: status,
          foreground: AppColors.warning,
          background: AppColors.warningSoft,
        );
      default:
        return GymStatusBadge.forStatus(status);
    }
  }

  GymIconName _getMethodIcon(String? method) {
    switch (method?.toLowerCase()) {
      case 'cash':
        return GymIconName.wallet;
      case 'credit card':
      case 'debit card':
      case 'bank transfer':
        return GymIconName.card;
      case 'check':
        return GymIconName.receipt;
      default:
        return GymIconName.receipt;
    }
  }

  Widget _chip(String label) {
    final active = _quickFilter == label;
    return ChoiceChip(
      label: Text(label),
      selected: active,
      showCheckmark: false,
      selectedColor: AppColors.obsidian,
      backgroundColor: AppColors.surface,
      labelStyle: AppTheme.bodyStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: active ? Colors.white : AppColors.obsidian,
      ),
      side: BorderSide(color: active ? AppColors.obsidian : AppColors.border),
      onSelected: (_) => _applyQuickFilter(label),
    );
  }

  Widget _filterButton({
    required GymIconName icon,
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return GymCard(
      radius: AppRadius.md,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      onTap: onTap,
      child: Row(
        children: [
          GymIcon(icon, size: 18, color: AppColors.accent),
          const SizedBox(width: 10),
          Text(label,
              style:
                  AppTheme.bodyStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.bodyStyle(fontSize: 13, color: AppColors.slate),
            ),
          ),
          const SizedBox(width: 4),
          const GymIcon(
            GymIconName.chevronRight,
            size: 18,
            color: AppColors.slateLight,
          ),
        ],
      ),
    );
  }

  Widget _paymentTile(BuildContext context, DetailedPayment dp) {
    final p = dp.payment;

    return GymCard(
      padding: const EdgeInsets.all(14),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => AddPaymentScreen(payment: p)),
      ),
      child: Row(
        children: [
          GymIcon(
            _getMethodIcon(p.method),
            color: AppColors.obsidian,
            size: 20,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${dp.customerFirstName} ${dp.customerLastName}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.bodyStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  DateFormat('MMM d, yyyy  h:mm a').format(p.paymentDate),
                  style: AppTheme.bodyStyle(
                    fontSize: 12,
                    color: AppColors.slate,
                    tabular: true,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '₱${p.amount.toStringAsFixed(2)}',
                style: AppTheme.displayStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.positive,
                  tabular: true,
                ),
              ),
              const SizedBox(height: 4),
              _statusBadge(p.status),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payments')),
      body: Consumer<PaymentProvider>(
        builder: (_, provider, __) {
          final filtered = provider.payments.where(_matchesFilters).toList();

          return Column(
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
                      hintText: 'Search payments...',
                      onChanged: provider.searchPayments,
                      trailing: InkWell(
                        onTap: () => setState(
                            () => _filtersExpanded = !_filtersExpanded),
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        child: Container(
                          height: 48,
                          width: 48,
                          alignment: Alignment.center,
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
                          child: GymIcon(
                            GymIconName.filter,
                            color: _filtersExpanded
                                ? Colors.white
                                : AppColors.obsidian,
                            size: 18,
                          ),
                        ),
                      ),
                    ),
                    AnimatedCrossFade(
                      firstChild: const SizedBox.shrink(),
                      secondChild: Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                _chip('All'),
                                _chip('Today'),
                                _chip('This Week'),
                                _chip('This Month'),
                              ],
                            ),
                            const SizedBox(height: 10),
                            _filterButton(
                              icon: GymIconName.calendar,
                              label: 'Date range',
                              value: _dateRange == null
                                  ? 'Any'
                                  : "${DateFormat('MMM d').format(_dateRange!.start)} – ${DateFormat('MMM d').format(_dateRange!.end)}",
                              onTap: _pickDateRange,
                            ),
                            const SizedBox(height: 8),
                            _filterButton(
                              icon: GymIconName.wallet,
                              label: 'Method',
                              value: _paymentMethod ?? 'Any',
                              onTap: _pickMethod,
                            ),
                            const SizedBox(height: 8),
                            _filterButton(
                              icon: GymIconName.info,
                              label: 'Status',
                              value: _paymentStatus ?? 'Any',
                              onTap: _pickStatus,
                            ),
                          ],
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
              Expanded(
                child: provider.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : filtered.isEmpty
                        ? GymEmptyState(
                            gymIcon: GymIconName.card,
                            title: 'No matching payments',
                            message:
                                'Record a membership payment or adjust your active filters.',
                            actionLabel: 'Receive payment',
                            onAction: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AddPaymentScreen(),
                              ),
                            ),
                          )
                        : RefreshIndicator(
                            color: AppColors.accent,
                            onRefresh: () => provider.fetchPayments(),
                            child: ListView.separated(
                              padding:
                                  const EdgeInsets.fromLTRB(16, 14, 16, 96),
                              itemCount: filtered.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, i) =>
                                  _paymentTile(context, filtered[i]),
                            ),
                          ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddPaymentScreen()),
        ),
        label: const Text('Receive payment'),
        icon: const GymIcon(GymIconName.plus, size: 18, color: Colors.white),
      ),
    );
  }
}
