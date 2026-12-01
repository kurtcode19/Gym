import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import 'package:gym/models/expense.dart';
import 'package:gym/providers/expense_provider.dart';
import 'package:gym/providers/pt_provider.dart';
import 'package:gym/providers/trainer_provider.dart';
import 'package:gym/theme/app_theme.dart';
import 'package:gym/widgets/gym_ui.dart';

class TrainerPayoutScreen extends StatefulWidget {
  const TrainerPayoutScreen({super.key});

  @override
  State<TrainerPayoutScreen> createState() => _TrainerPayoutScreenState();
}

class _TrainerPayoutScreenState extends State<TrainerPayoutScreen> {
  String? _selectedTrainerId;
  DateTimeRange _dateRange = DateTimeRange(
    start: DateTime.now().subtract(const Duration(days: 30)),
    end: DateTime.now(),
  );

  @override
  Widget build(BuildContext context) {
    final trainerProvider = Provider.of<TrainerProvider>(context);
    final ptProvider = Provider.of<PTProvider>(context);

    int sessionCount = 0;
    double totalPay = 0.0;
    double rate = 0.0;

    if (_selectedTrainerId != null) {
      final trainer = trainerProvider.trainers.firstWhere(
        (t) => t.trainerId == _selectedTrainerId,
      );
      rate = trainer.ratePerSession;
      sessionCount = ptProvider.countEligibleSessions(
        _selectedTrainerId!,
        _dateRange.start,
        _dateRange.end,
      );
      totalPay = sessionCount * rate;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Trainer payroll')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 110),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GymCard(
              radius: AppRadius.md,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              onTap: _selectRange,
              child: Row(
                children: [
                  const Icon(Icons.date_range_outlined,
                      size: 18, color: AppColors.accent),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "${DateFormat('MMM d, yyyy').format(_dateRange.start)} – ${DateFormat('MMM d, yyyy').format(_dateRange.end)}",
                      style: AppTheme.bodyStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        tabular: true,
                      ),
                    ),
                  ),
                  Text(
                    'Change',
                    style: AppTheme.bodyStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.accent,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: 'Select trainer',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
              initialValue: _selectedTrainerId,
              items: trainerProvider.trainers
                  .map(
                    (t) => DropdownMenuItem(
                      value: t.trainerId,
                      child: Text('${t.firstName} ${t.lastName}'),
                    ),
                  )
                  .toList(),
              onChanged: (val) => setState(() => _selectedTrainerId = val),
            ),
            const SizedBox(height: 20),
            if (_selectedTrainerId == null)
              const GymEmptyState(
                icon: Icons.account_balance_wallet_outlined,
                title: 'Select a trainer',
                message:
                    'Choose a trainer above to calculate unpaid PT sessions in this date range.',
              )
            else
              _paySummaryCard(totalPay, sessionCount, rate),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: (_selectedTrainerId == null || totalPay == 0)
                  ? null
                  : () => _confirmPayout(context, totalPay, sessionCount),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: Colors.white,
              ),
              child: const Text('Record payout'),
            ),
          ),
        ),
      ),
    );
  }

  Widget _paySummaryCard(double totalPay, int sessionCount, double rate) {
    final currency = NumberFormat.currency(locale: 'en_PH', symbol: '₱');

    return GymCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total payable',
            style: AppTheme.bodyStyle(fontSize: 13, color: AppColors.slate),
          ),
          const SizedBox(height: 6),
          Text(
            currency.format(totalPay),
            style: AppTheme.displayStyle(
              fontSize: 36,
              fontWeight: FontWeight.w700,
              color: AppColors.obsidian,
              letterSpacing: -1.0,
              tabular: true,
            ),
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$sessionCount eligible PT ${sessionCount == 1 ? 'session' : 'sessions'}',
                style: AppTheme.bodyStyle(
                  fontSize: 13,
                  color: AppColors.slate,
                  tabular: true,
                ),
              ),
              Text(
                '${currency.format(rate)} / session',
                style: AppTheme.displayStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.obsidian,
                  tabular: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _selectRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      initialDateRange: _dateRange,
    );
    if (picked != null) {
      setState(() => _dateRange = picked);
    }
  }

  void _confirmPayout(BuildContext context, double amount, int sessions) {
    final trainer = Provider.of<TrainerProvider>(context, listen: false)
        .trainers
        .firstWhere((t) => t.trainerId == _selectedTrainerId);
    final ptProvider = Provider.of<PTProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm payout'),
        content: Text(
          'Record ₱${amount.toStringAsFixed(2)} for ${trainer.firstName} ($sessions PT sessions) as a salary expense?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final newExpense = Expense(
                expenseId: const Uuid().v4(),
                category: 'Salaries',
                description:
                    'PT Payout: ${trainer.firstName} ($sessions sessions)',
                amount: amount,
                expenseDate: DateTime.now(),
              );

              await Provider.of<ExpenseProvider>(context, listen: false)
                  .addExpense(newExpense);

              await ptProvider.markSessionsAsTrainerPaid(
                _selectedTrainerId!,
                _dateRange.start,
                _dateRange.end,
              );

              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Payout recorded.')),
                );
              }
            },
            child: const Text('Confirm and save'),
          ),
        ],
      ),
    );
  }
}
