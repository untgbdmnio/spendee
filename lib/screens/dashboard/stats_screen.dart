import 'package:flutter/material.dart';
import '../../core/service/database_service.dart';
import '../../core/service/transaction_service.dart';
import '../../utils/formatters.dart';
import '../../widgets/custom_app_bar.dart';

class StatsScreen extends StatefulWidget {
  final List<TransactionWithCategory>? transactions;
  final VoidCallback? onRefresh;

  const StatsScreen({super.key, this.transactions, this.onRefresh});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  bool _isLoading = false;
  List<TransactionWithCategory> _localTransactions = [];
  Map<String, double> _categorySpending = {};
  List<double> _weeklySpending = List.filled(7, 0.0);
  double _maxWeeklySpending = 0.0;
  double _totalMonthlyExpense = 0.0;
  String _selectedPeriod = 'Monthly'; // 'Weekly' or 'Monthly'

  final List<Color> _categoryColors = [
    Colors.blue,
    Colors.orange,
    Colors.purple,
    Colors.teal,
    Colors.pink,
    Colors.amber,
    Colors.indigo,
    Colors.cyan,
  ];

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    if (widget.transactions == null) {
      setState(() => _isLoading = true);
      _localTransactions = await DatabaseService.transaction.getAllTransactions();
      setState(() => _isLoading = false);
    }
    _processStats();
  }

  @override
  void didUpdateWidget(covariant StatsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.transactions != widget.transactions) {
      _processStats();
    }
  }

  void _processStats() {
    final allData = widget.transactions ?? _localTransactions;
    final now = DateTime.now();
    DateTime startDate;

    if (_selectedPeriod == 'Weekly') {
      startDate = DateTime(
        now.year,
        now.month,
        now.day,
      ).subtract(const Duration(days: 6));
    } else {
      startDate = DateTime(now.year, now.month, 1);
    }

    // Filter expenses based on period
    final filteredExpenses = allData
        .where(
          (t) =>
              t.transaction.isExpense &&
              t.transaction.date.isAfter(
                startDate.subtract(const Duration(seconds: 1)),
              ),
        )
        .toList();

    // Calculate total expense for the period
    _totalMonthlyExpense = filteredExpenses.fold(
      0.0,
      (sum, t) => sum + t.transaction.amount,
    );

    // Calculate category breakdown
    Map<String, double> catMap = {};
    for (var t in filteredExpenses) {
      final catName = t.category.name;
      catMap[catName] = (catMap[catName] ?? 0.0) + t.transaction.amount;
    }

    // Calculate weekly spending (last 7 days)
    List<double> weekly = List.filled(7, 0.0);
    for (int i = 0; i < 7; i++) {
      final targetDate = DateTime(
        now.year,
        now.month,
        now.day,
      ).subtract(Duration(days: 6 - i));

      final dayExpenses = allData.where((t) {
        final d = t.transaction.date;
        return t.transaction.isExpense &&
            d.year == targetDate.year &&
            d.month == targetDate.month &&
            d.day == targetDate.day;
      });

      weekly[i] = dayExpenses.fold(0.0, (sum, t) => sum + t.transaction.amount);
    }

    _maxWeeklySpending = weekly.isEmpty
        ? 0
        : weekly.reduce((a, b) => a > b ? a : b);
    if (_maxWeeklySpending == 0)
      _maxWeeklySpending = 1.0; // Avoid division by zero

    setState(() {
      _categorySpending = catMap;
      _weeklySpending = weekly;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final sortedCategories = _categorySpending.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            if (widget.onRefresh != null) widget.onRefresh!();
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomAppBar(
                  title: 'Statistics',
                  subtitle: 'Track your financial growth',
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildPeriodSelector(),
                      const SizedBox(height: 24),
                      _buildMainCard(),
                      const SizedBox(height: 32),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Spending Categories',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            _selectedPeriod,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      sortedCategories.isEmpty
                          ? _buildEmptyState()
                          : Column(
                              children: List.generate(sortedCategories.length, (
                                index,
                              ) {
                                final entry = sortedCategories[index];
                                return _buildCategoryStat(
                                  entry.key,
                                  entry.value,
                                  _totalMonthlyExpense,
                                  _categoryColors[index %
                                      _categoryColors.length],
                                );
                              }),
                            ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPeriodSelector() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Theme.of(
          context,
        ).colorScheme.surfaceContainerHighest.withOpacity(0.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [_buildPeriodButton('Weekly'), _buildPeriodButton('Monthly')],
      ),
    );
  }

  Widget _buildPeriodButton(String label) {
    bool isSelected = _selectedPeriod == label;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() => _selectedPeriod = label);
          _processStats();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Theme.of(
                        context,
                      ).colorScheme.primary.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: isSelected
                    ? Colors.white
                    : Theme.of(context).colorScheme.onSurfaceVariant,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMainCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
        border: Border.all(color: Colors.grey.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$_selectedPeriod Expense',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    CurrencyFormat.convertToIdr(_totalMonthlyExpense, 0),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _selectedPeriod == 'Weekly' ? 'Last 7 Days' : 'This Month',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 40),
          SizedBox(
            height: 150,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(7, (index) {
                final date = DateTime.now().subtract(Duration(days: 6 - index));
                final dayLabel = _getDayLabel(date.weekday);
                return _buildBar(
                  _weeklySpending[index] / _maxWeeklySpending,
                  dayLabel,
                  _weeklySpending[index] > 0,
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  String _getDayLabel(int weekday) {
    switch (weekday) {
      case DateTime.monday:
        return 'M';
      case DateTime.tuesday:
        return 'T';
      case DateTime.wednesday:
        return 'W';
      case DateTime.thursday:
        return 'T';
      case DateTime.friday:
        return 'F';
      case DateTime.saturday:
        return 'S';
      case DateTime.sunday:
        return 'S';
      default:
        return '';
    }
  }

  Widget _buildBar(double heightFactor, String label, bool hasData) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 500),
          width: 14,
          height: (120 * heightFactor).clamp(hasData ? 6 : 2, 120),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Theme.of(context).colorScheme.primary,
                Theme.of(context).colorScheme.primary.withOpacity(0.6),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(8),
            boxShadow: hasData
                ? [
                    BoxShadow(
                      color: Theme.of(context).primaryColor.withOpacity(0.2),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: hasData
                ? Theme.of(context).colorScheme.onSurface
                : Theme.of(
                    context,
                  ).colorScheme.onSurfaceVariant.withOpacity(0.5),
            fontWeight: hasData ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryStat(
    String title,
    double amount,
    double total,
    Color categoryColor,
  ) {
    double progress = total > 0 ? amount / total : 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant.withOpacity(0.3),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: categoryColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    CurrencyFormat.convertToIdr(amount, 0),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: categoryColor,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    '${(progress * 100).toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontSize: 10,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Stack(
            children: [
              Container(
                height: 4,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              FractionallySizedBox(
                widthFactor: progress,
                child: Container(
                  height: 4,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [categoryColor, categoryColor.withOpacity(0.5)],
                    ),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        children: [
          const SizedBox(height: 40),
          Icon(
            Icons.bar_chart_rounded,
            size: 64,
            color: Colors.grey.withOpacity(0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'No transaction data available',
            style: TextStyle(color: Colors.grey.withOpacity(0.8)),
          ),
        ],
      ),
    );
  }
}
