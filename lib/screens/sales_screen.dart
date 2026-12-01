import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:gym/providers/sale_provider.dart';
import 'package:gym/screens/add_sale_screen.dart';
import 'package:gym/theme/app_theme.dart';
import 'package:gym/widgets/gym_icons.dart';
import 'package:gym/widgets/gym_ui.dart';

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  bool _filtersExpanded = false;
  String _quickFilter = 'All';
  DateTimeRange? _selectedDateRange;
  String? _selectedPaymentMethod;

  void _applyQuickFilter(String filter) {
    final now = DateTime.now();
    DateTime start;
    DateTime end;

    setState(() {
      _quickFilter = filter;
      if (filter == 'All') {
        _selectedDateRange = null;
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

      _selectedDateRange = DateTimeRange(start: start, end: end);
    });
  }

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 3),
      lastDate: DateTime(now.year + 3),
      initialDateRange: _selectedDateRange ??
          DateTimeRange(start: DateTime(now.year, now.month, 1), end: now),
    );

    if (picked != null) {
      setState(() {
        _selectedDateRange = picked;
        _quickFilter = 'Custom';
      });
    }
  }

  Future<void> _pickPaymentMethod() async {
    final method = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Payment method'),
        children: [
          SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, null),
              child: const Text('Any')),
          SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, 'Cash'),
              child: const Text('Cash')),
          SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, 'Credit Card'),
              child: const Text('Credit Card')),
          SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, 'Debit Card'),
              child: const Text('Debit Card')),
          SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, 'Bank Transfer'),
              child: const Text('Bank Transfer')),
          SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, 'Other'),
              child: const Text('Other')),
        ],
      ),
    );

    setState(() {
      _selectedPaymentMethod = method;
      _quickFilter = 'Custom';
    });
  }

  bool _saleMatchesFilters(DetailedSale ds) {
    final sale = ds.sale;
    if (_selectedDateRange != null) {
      if (sale.saleDate.isBefore(_selectedDateRange!.start) ||
          sale.saleDate.isAfter(_selectedDateRange!.end)) {
        return false;
      }
    }
    if (_selectedPaymentMethod != null &&
        sale.paymentMethod != _selectedPaymentMethod) {
      return false;
    }
    return true;
  }

  Widget _quickFilterChip(String label) {
    final selected = _quickFilter == label;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      selectedColor: AppColors.obsidian,
      backgroundColor: AppColors.surface,
      labelStyle: AppTheme.bodyStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: selected ? Colors.white : AppColors.obsidian,
      ),
      side: BorderSide(
        color: selected ? AppColors.obsidian : AppColors.border,
      ),
      onSelected: (_) => _applyQuickFilter(label),
    );
  }

  Widget _inlineFilterButton({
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
          Text(
            label,
            style: AppTheme.bodyStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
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

  Widget _buildTopProductsReport(List<DetailedSale> sales) {
    final Map<String, Map<String, dynamic>> stats = {};

    for (final s in sales) {
      for (final item in s.items) {
        final name = item.productName;
        final qty = item.saleItem.quantity;
        final value = qty * item.saleItem.unitPrice;
        stats.putIfAbsent(name, () => {'qty': 0, 'value': 0.0, 'name': name});
        stats[name]!['qty'] = (stats[name]!['qty'] as int) + qty;
        stats[name]!['value'] = (stats[name]!['value'] as double) + value;
      }
    }

    if (stats.isEmpty) return const SizedBox.shrink();

    final sorted = stats.values.toList()
      ..sort((a, b) => (b['qty'] as int).compareTo(a['qty'] as int));
    final top3 = sorted.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const GymSectionHeader(title: 'Top products'),
        const SizedBox(height: 10),
        GymCard(
          child: Column(
            children: List.generate(top3.length, (i) {
              final p = top3[i];
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    child: Row(
                      children: [
                        const GymIcon(
                          GymIconName.box,
                          size: 18,
                          color: AppColors.obsidian,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p['name'] as String,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.bodyStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                '${p['qty']} sold',
                                style: AppTheme.bodyStyle(
                                  fontSize: 12,
                                  color: AppColors.slate,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '₱${(p['value'] as double).toStringAsFixed(2)}',
                          style: AppTheme.displayStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.positive,
                            tabular: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (i < top3.length - 1) const Divider(),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _saleCard(BuildContext context, DetailedSale ds, SaleProvider sp) {
    final sale = ds.sale;
    final currency = NumberFormat.currency(locale: 'en_PH', symbol: '₱');

    return GymCard(
      padding: const EdgeInsets.all(14),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => AddSaleScreen(detailedSale: ds)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  DateFormat('dd').format(sale.saleDate),
                  style: AppTheme.displayStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    tabular: true,
                  ),
                ),
                Text(
                  DateFormat('MMM').format(sale.saleDate),
                  style: AppTheme.bodyStyle(
                    fontSize: 10,
                    color: AppColors.slate,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${ds.customerFirstName} ${ds.customerLastName}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.bodyStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  ds.items.map((i) => i.productName).join(', '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.bodyStyle(
                    fontSize: 13,
                    color: AppColors.slate,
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
                currency.format(sale.totalAmount),
                style: AppTheme.displayStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.obsidian,
                  tabular: true,
                ),
              ),
              const SizedBox(height: 4),
              InkWell(
                onTap: () => _confirmDelete(context, sp, sale.saleId),
                borderRadius: BorderRadius.circular(AppRadius.sm),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: GymIcon(
                    GymIconName.trash,
                    color: AppColors.danger,
                    size: 17,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, SaleProvider sp, String saleId) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Delete sale?'),
        content: const Text('This sale record will be permanently removed.'),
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
              sp.deleteSale(saleId);
              Navigator.pop(dialogCtx);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Widget _statCard(String title, String value, GymIconName icon, Color color) {
    return Expanded(
      child: GymCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                GymIcon(icon, size: 16, color: color),
                const SizedBox(width: 6),
                Text(
                  title,
                  style: AppTheme.bodyStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.slate,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.displayStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.obsidian,
                tabular: true,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sales')),
      body: Consumer<SaleProvider>(
        builder: (context, saleProvider, _) {
          final filtered =
              saleProvider.sales.where(_saleMatchesFilters).toList();
          final totalSales = filtered.length;
          final totalRevenue =
              filtered.fold(0.0, (sum, s) => sum + s.sale.totalAmount);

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
                      hintText: 'Search sales...',
                      onChanged: saleProvider.searchSales,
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
                                _quickFilterChip('All'),
                                _quickFilterChip('Today'),
                                _quickFilterChip('This Week'),
                                _quickFilterChip('This Month'),
                              ],
                            ),
                            const SizedBox(height: 10),
                            _inlineFilterButton(
                              icon: GymIconName.calendar,
                              label: 'Date range',
                              value: _selectedDateRange == null
                                  ? 'Any'
                                  : "${DateFormat('MMM d').format(_selectedDateRange!.start)} – ${DateFormat('MMM d').format(_selectedDateRange!.end)}",
                              onTap: _pickDateRange,
                            ),
                            const SizedBox(height: 8),
                            _inlineFilterButton(
                              icon: GymIconName.wallet,
                              label: 'Payment',
                              value: _selectedPaymentMethod ?? 'Any',
                              onTap: _pickPaymentMethod,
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
                child: saleProvider.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : RefreshIndicator(
                        color: AppColors.accent,
                        onRefresh: () => saleProvider.fetchSales(),
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
                          children: [
                            Row(
                              children: [
                                _statCard(
                                  'Transactions',
                                  '$totalSales',
                                  GymIconName.receipt,
                                  AppColors.accent,
                                ),
                                const SizedBox(width: 10),
                                _statCard(
                                  'Revenue',
                                  NumberFormat.currency(
                                    locale: 'en_PH',
                                    symbol: '₱',
                                    decimalDigits: 0,
                                  ).format(totalRevenue),
                                  GymIconName.wallet,
                                  AppColors.positive,
                                ),
                              ],
                            ),
                            if (filtered.isNotEmpty) ...[
                              const SizedBox(height: 18),
                              _buildTopProductsReport(filtered),
                            ],
                            const SizedBox(height: 20),
                            const GymSectionHeader(title: 'History'),
                            const SizedBox(height: 10),
                            if (filtered.isEmpty)
                              GymEmptyState(
                                gymIcon: GymIconName.receipt,
                                title: 'No sales recorded',
                                message:
                                    'Record a product sale or adjust your active filters.',
                                actionLabel: 'New sale',
                                onAction: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const AddSaleScreen(),
                                  ),
                                ),
                              )
                            else
                              ...filtered.map(
                                (ds) => Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: _saleCard(context, ds, saleProvider),
                                ),
                              ),
                          ],
                        ),
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const GymIcon(GymIconName.plus, size: 18, color: Colors.white),
        label: const Text('New sale'),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddSaleScreen()),
        ),
      ),
    );
  }
}
