import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'package:gym/providers/attendance_provider.dart';
import 'package:gym/providers/expense_provider.dart';
import 'package:gym/providers/payment_provider.dart';
import 'package:gym/providers/pt_provider.dart';
import 'package:gym/providers/sale_provider.dart';
import 'package:gym/providers/trainer_package_provider.dart';
import 'package:gym/theme/app_theme.dart';
import 'package:gym/widgets/gym_ui.dart';

class FinanceReportScreen extends StatefulWidget {
  const FinanceReportScreen({super.key});

  @override
  State<FinanceReportScreen> createState() => _FinanceReportScreenState();
}

class _FinanceReportScreenState extends State<FinanceReportScreen> {
  DateTime _startDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _endDate = DateTime.now();
  bool _showTrendChart = true;

  static const Color _salesColor = AppColors.obsidian;
  static const Color _membershipColor = AppColors.accent;
  static const Color _walkInColor = AppColors.warning;
  static const Color _ptColor = Color(0xFF475569);

  Future<void> _selectDateRange(BuildContext context) async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      initialDateRange: DateTimeRange(start: _startDate, end: _endDate),
    );

    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final saleProvider = Provider.of<SaleProvider>(context);
    final paymentProvider = Provider.of<PaymentProvider>(context);
    final expenseProvider = Provider.of<ExpenseProvider>(context);
    final attendanceProvider = Provider.of<AttendanceProvider>(context);
    final ptProvider = Provider.of<PTProvider>(context);
    final packageProvider = Provider.of<TrainerPackageProvider>(context);

    if (saleProvider.isLoading ||
        paymentProvider.isLoading ||
        expenseProvider.isLoading ||
        attendanceProvider.isLoading ||
        ptProvider.isLoading ||
        packageProvider.isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Financial report')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    bool inRange(DateTime date) =>
        date.isAfter(_startDate.subtract(const Duration(days: 1))) &&
        date.isBefore(_endDate.add(const Duration(days: 1)));

    final salesInPeriod =
        saleProvider.sales.where((s) => inRange(s.sale.saleDate));
    final paymentsInPeriod =
        paymentProvider.payments.where((p) => inRange(p.payment.paymentDate));
    final expensesInPeriod =
        expenseProvider.expenses.where((e) => inRange(e.expenseDate));
    final walkInsInPeriod = attendanceProvider.attendanceRecords.where(
      (a) => inRange(a.attendance.date) && a.attendance.amountPaid > 0,
    );
    final ptCashSessions = ptProvider.sessions.where(
      (s) =>
          inRange(s.session.startTime) &&
          s.session.packageId == null &&
          s.session.isPaid,
    );
    final packageSales = packageProvider.packages.where(
      (p) => inRange(p.package.startDate),
    );

    final totalSales =
        salesInPeriod.fold(0.0, (sum, item) => sum + item.sale.totalAmount);
    final totalMembershipPayments =
        paymentsInPeriod.fold(0.0, (sum, item) => sum + item.payment.amount);
    final totalWalkIns = walkInsInPeriod.fold(
        0.0, (sum, item) => sum + item.attendance.amountPaid);
    final totalPackageIncome =
        packageSales.fold(0.0, (sum, item) => sum + item.package.price);
    final totalPTCashIncome =
        ptCashSessions.fold(0.0, (sum, item) => sum + item.session.cost);
    final totalPTIncome = totalPackageIncome + totalPTCashIncome;
    final totalExpenses =
        expensesInPeriod.fold(0.0, (sum, item) => sum + item.amount);

    final totalIncome =
        totalSales + totalMembershipPayments + totalWalkIns + totalPTIncome;
    final netProfit = totalIncome - totalExpenses;

    final rangeDays = List.generate(
      _endDate.difference(_startDate).inDays + 1,
      (i) => _startDate.add(Duration(days: i)),
    );

    final dailyRevenue = rangeDays.map((day) {
      double total = 0;
      total += salesInPeriod
          .where((s) => _isSameDay(s.sale.saleDate, day))
          .fold(0.0, (sum, s) => sum + s.sale.totalAmount);
      total += paymentsInPeriod
          .where((p) => _isSameDay(p.payment.paymentDate, day))
          .fold(0.0, (sum, p) => sum + p.payment.amount);
      total += walkInsInPeriod
          .where((a) => _isSameDay(a.attendance.date, day))
          .fold(0.0, (sum, a) => sum + a.attendance.amountPaid);
      return total;
    }).toList();

    final currency = NumberFormat.currency(locale: 'en_PH', symbol: '₱');

    return Scaffold(
      appBar: AppBar(title: const Text('Financial report')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 36),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Date Range Selector
            GymCard(
              radius: AppRadius.md,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              onTap: () => _selectDateRange(context),
              child: Row(
                children: [
                  const Icon(Icons.date_range_outlined,
                      size: 18, color: AppColors.accent),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "${DateFormat('MMM d, yyyy').format(_startDate)} – ${DateFormat('MMM d, yyyy').format(_endDate)}",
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

            // Editorial Net Profit Ledger Card
            GymCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Net profit',
                        style: AppTheme.bodyStyle(
                          fontSize: 13,
                          color: AppColors.slate,
                        ),
                      ),
                      GymStatusBadge(
                        label: netProfit >= 0 ? 'Positive' : 'Deficit',
                        foreground: netProfit >= 0
                            ? AppColors.positive
                            : AppColors.danger,
                        background: netProfit >= 0
                            ? AppColors.positiveSoft
                            : AppColors.dangerSoft,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    currency.format(netProfit),
                    style: AppTheme.displayStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w700,
                      color: AppColors.obsidian,
                      letterSpacing: -1.0,
                      tabular: true,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Income & Expenses Row
            Row(
              children: [
                Expanded(
                  child: _buildDetailCard(
                    'Total income',
                    totalIncome,
                    Icons.arrow_upward_rounded,
                    AppColors.positive,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildDetailCard(
                    'Total expenses',
                    totalExpenses,
                    Icons.arrow_downward_rounded,
                    AppColors.danger,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 28),

            // Collapsible Revenue Trend
            InkWell(
              onTap: () => setState(() => _showTrendChart = !_showTrendChart),
              borderRadius: BorderRadius.circular(AppRadius.sm),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: GymSectionHeader(
                  title: 'Revenue trend',
                  trailing: AnimatedRotation(
                    turns: _showTrendChart ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.slate,
                    ),
                  ),
                ),
              ),
            ),
            AnimatedCrossFade(
              firstChild: const SizedBox.shrink(),
              secondChild: Padding(
                padding: const EdgeInsets.only(top: 12),
                child: GymCard(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                  child: SizedBox(
                    height: 180,
                    child: LineChart(
                      LineChartData(
                        minY: 0,
                        titlesData: const FlTitlesData(show: false),
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          getDrawingHorizontalLine: (_) => const FlLine(
                            color: AppColors.border,
                            strokeWidth: 1,
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        lineBarsData: [
                          LineChartBarData(
                            spots: [
                              for (int i = 0; i < dailyRevenue.length; i++)
                                FlSpot(i.toDouble(), dailyRevenue[i]),
                            ],
                            isCurved: true,
                            color: AppColors.accent,
                            barWidth: 2.5,
                            dotData: const FlDotData(show: false),
                            belowBarData: BarAreaData(
                              show: true,
                              color: AppColors.accent.withValues(alpha: 0.12),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              crossFadeState: _showTrendChart
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 220),
            ),

            const SizedBox(height: 28),

            const GymSectionHeader(title: 'Revenue sources'),
            const SizedBox(height: 12),
            GymCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  SizedBox(
                    height: 180,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 3,
                        centerSpaceRadius: 48,
                        borderData: FlBorderData(show: false),
                        sections: _buildIncomeSections(
                          totalSales,
                          totalMembershipPayments,
                          totalWalkIns,
                          totalPTIncome,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildLegendItem('Product sales', totalSales, _salesColor),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Divider(),
                  ),
                  _buildLegendItem(
                      'Memberships', totalMembershipPayments, _membershipColor),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Divider(),
                  ),
                  _buildLegendItem('Walk-ins', totalWalkIns, _walkInColor),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Divider(),
                  ),
                  _buildLegendItem(
                      'Personal training', totalPTIncome, _ptColor),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Widget _buildDetailCard(
      String title, double value, IconData icon, Color color) {
    return GymCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.bodyStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.slate,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            NumberFormat.compactCurrency(locale: 'en_PH', symbol: '₱')
                .format(value),
            style: AppTheme.displayStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.obsidian,
              tabular: true,
            ),
          ),
        ],
      ),
    );
  }

  List<PieChartSectionData> _buildIncomeSections(
    double sales,
    double membership,
    double walkIns,
    double pt,
  ) {
    final total = sales + membership + walkIns + pt;
    if (total == 0) {
      return [
        PieChartSectionData(
          color: AppColors.surfaceMuted,
          value: 100,
          radius: 36,
          showTitle: false,
        ),
      ];
    }

    PieChartSectionData section(double val, Color color) {
      final pct = ((val / total) * 100).round();
      return PieChartSectionData(
        color: color,
        value: val,
        title: pct >= 8 ? '$pct%' : '',
        radius: 38,
        titleStyle: AppTheme.bodyStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      );
    }

    return [
      if (sales > 0) section(sales, _salesColor),
      if (membership > 0) section(membership, _membershipColor),
      if (walkIns > 0) section(walkIns, _walkInColor),
      if (pt > 0) section(pt, _ptColor),
    ];
  }

  Widget _buildLegendItem(String label, double value, Color color) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: AppTheme.bodyStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Text(
          NumberFormat.currency(locale: 'en_PH', symbol: '₱', decimalDigits: 0)
              .format(value),
          style: AppTheme.displayStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            tabular: true,
          ),
        ),
      ],
    );
  }
}
