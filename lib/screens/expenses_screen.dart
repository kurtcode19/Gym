import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:gym/models/expense.dart';
import 'package:gym/providers/expense_provider.dart';
import 'package:gym/screens/add_expense_screen.dart';
import 'package:gym/theme/app_theme.dart';
import 'package:gym/widgets/gym_icons.dart';
import 'package:gym/widgets/gym_ui.dart';

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  bool _filtersExpanded = false;
  String _quickFilter = 'All';
  DateTimeRange? _selectedRange;

  void _applyQuickFilter(String label) {
    final now = DateTime.now();
    late DateTime start;
    late DateTime end;

    if (label == 'All') {
      setState(() {
        _quickFilter = 'All';
        _selectedRange = null;
      });
      return;
    }

    if (label == 'Today') {
      start = DateTime(now.year, now.month, now.day);
      end = start.add(const Duration(hours: 23, minutes: 59));
    } else if (label == 'This Week') {
      start = DateTime(now.year, now.month, now.day)
          .subtract(Duration(days: now.weekday - 1));
      end = start.add(const Duration(days: 6, hours: 23, minutes: 59));
    } else {
      start = DateTime(now.year, now.month, 1);
      end = DateTime(now.year, now.month + 1, 1)
          .subtract(const Duration(seconds: 1));
    }

    setState(() {
      _quickFilter = label;
      _selectedRange = DateTimeRange(start: start, end: end);
    });
  }

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 3),
      lastDate: DateTime(now.year + 3),
      initialDateRange: _selectedRange ??
          DateTimeRange(start: DateTime(now.year, now.month, 1), end: now),
    );

    if (picked != null) {
      setState(() {
        _selectedRange = picked;
        _quickFilter = 'Custom';
      });
    }
  }

  bool _matchesFilters(Expense e) {
    if (_selectedRange != null) {
      if (e.expenseDate.isBefore(_selectedRange!.start) ||
          e.expenseDate.isAfter(_selectedRange!.end)) {
        return false;
      }
    }
    return true;
  }

  GymIconName _getCategoryIcon(String category) {
    switch (category) {
      case 'Rent':
        return GymIconName.receipt;
      case 'Utilities':
        return GymIconName.settings;
      case 'Salaries':
        return GymIconName.users;
      case 'Maintenance':
        return GymIconName.wrench;
      case 'Supplies':
        return GymIconName.box;
      case 'Marketing':
        return GymIconName.reports;
      default:
        return GymIconName.trendDown;
    }
  }

  Widget _chip(String label) {
    final active = _quickFilter == label;
    return ChoiceChip(
      selected: active,
      showCheckmark: false,
      label: Text(label),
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

  void _confirmDelete(BuildContext ctx, ExpenseProvider provider, Expense e) {
    showDialog(
      context: ctx,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Delete expense?'),
        content: Text(
          'Remove ${e.category} (₱${e.amount.toStringAsFixed(2)})? This cannot be undone.',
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
            onPressed: () {
              provider.deleteExpense(e.expenseId);
              Navigator.pop(dialogCtx);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(locale: 'en_PH', symbol: '₱');

    return Scaffold(
      appBar: AppBar(title: const Text('Expenses')),
      body: Consumer<ExpenseProvider>(
        builder: (context, provider, _) {
          final filtered = provider.expenses.where(_matchesFilters).toList();
          final totalAmount = filtered.fold(0.0, (sum, e) => sum + e.amount);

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
                      hintText: 'Search expenses...',
                      onChanged: provider.searchExpenses,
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
                      duration: const Duration(milliseconds: 200),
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
                            GymCard(
                              radius: AppRadius.md,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 11),
                              onTap: _pickRange,
                              child: Row(
                                children: [
                                  const GymIcon(GymIconName.calendar,
                                      size: 18, color: AppColors.accent),
                                  const SizedBox(width: 10),
                                  Text(
                                    'Date range',
                                    style: AppTheme.bodyStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _selectedRange == null
                                          ? 'Any'
                                          : "${DateFormat('MMM d').format(_selectedRange!.start)} – ${DateFormat('MMM d').format(_selectedRange!.end)}",
                                      textAlign: TextAlign.right,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTheme.bodyStyle(
                                        fontSize: 13,
                                        color: AppColors.slate,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const GymIcon(GymIconName.chevronRight,
                                      size: 18, color: AppColors.slateLight),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      crossFadeState: _filtersExpanded
                          ? CrossFadeState.showSecond
                          : CrossFadeState.showFirst,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                child: GymCard(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Total expenses',
                            style: AppTheme.bodyStyle(
                              fontSize: 13,
                              color: AppColors.slate,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            currency.format(totalAmount),
                            style: AppTheme.displayStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: AppColors.danger,
                              tabular: true,
                            ),
                          ),
                        ],
                      ),
                      GymStatusBadge(
                        label: '${filtered.length} entries',
                        foreground: AppColors.slate,
                        background: AppColors.surfaceMuted,
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: provider.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : filtered.isEmpty
                        ? GymEmptyState(
                            gymIcon: GymIconName.trendDown,
                            title: 'No matching expenses',
                            message:
                                'Log rent, utilities, salaries, or maintenance costs to track net profit.',
                            actionLabel: 'Record expense',
                            onAction: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AddExpenseScreen(),
                              ),
                            ),
                          )
                        : RefreshIndicator(
                            color: AppColors.accent,
                            onRefresh: () => provider.fetchExpenses(),
                            child: ListView.separated(
                              padding:
                                  const EdgeInsets.fromLTRB(16, 8, 16, 96),
                              itemCount: filtered.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (_, i) {
                                final e = filtered[i];
                                return GymCard(
                                  padding: const EdgeInsets.all(14),
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          AddExpenseScreen(expense: e),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      GymIcon(
                                        _getCategoryIcon(e.category),
                                        color: AppColors.danger,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              e.category,
                                              style: AppTheme.bodyStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              DateFormat('MMM d, yyyy')
                                                  .format(e.expenseDate),
                                              style: AppTheme.bodyStyle(
                                                fontSize: 12,
                                                color: AppColors.slate,
                                                tabular: true,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                            currency.format(e.amount),
                                            style: AppTheme.displayStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.danger,
                                              tabular: true,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          InkWell(
                                            onTap: () => _confirmDelete(
                                                context, provider, e),
                                            borderRadius: BorderRadius.circular(
                                                AppRadius.sm),
                                            child: const Padding(
                                              padding: EdgeInsets.all(4),
                                              child: GymIcon(
                                                GymIconName.trash,
                                                size: 17,
                                                color: AppColors.slateLight,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const GymIcon(GymIconName.plus, size: 18, color: Colors.white),
        label: const Text('Record expense'),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
        ),
      ),
    );
  }
}
