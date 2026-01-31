import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:spendee/core/database/database.dart';
import 'package:spendee/core/service/database_service.dart';
import 'package:spendee/core/service/transaction_service.dart';
import 'package:spendee/utils/formatters.dart';
import '../../../widgets/custom_app_bar.dart';

class HomeTab extends StatefulWidget {
  final List<TransactionWithCategory> transactions;
  final double totalBalance;
  final VoidCallback? onRefresh;

  const HomeTab({
    super.key,
    required this.transactions,
    required this.totalBalance,
    this.onRefresh,
  });

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  bool _isDescending = true;

  String _getGreetings() {
    final hour = DateTime.now().hour;

    if (hour >= 5 && hour < 12) {
      return 'Good Morning,'; // 05:00 - 11:59
    } else if (hour >= 12 && hour < 17) {
      return 'Good Afternoon,'; // 12:00 - 16:59
    } else if (hour >= 17 && hour < 21) {
      return 'Good Evening,'; // 17:00 - 20:59
    } else {
      return 'Good Night,'; // 21:00 - 04:59 (Malam larut/Dini hari)
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));

    // Filter transactions for today only for the list
    final todayTransactions = widget.transactions.where((t) {
      return t.transaction.date.isAfter(
            today.subtract(const Duration(seconds: 1)),
          ) &&
          t.transaction.date.isBefore(tomorrow);
    }).toList();

    // Sort today's transactions locally based on _isDescending
    final sortedTodayTransactions =
        List<TransactionWithCategory>.from(todayTransactions)..sort(
          (a, b) => _isDescending
              ? b.transaction.date.compareTo(a.transaction.date)
              : a.transaction.date.compareTo(b.transaction.date),
        );

    double totalBalance = widget.totalBalance;
    double totalIncome = widget.transactions
        .where((i) => !i.transaction.isExpense)
        .fold(0.0, (sum, item) => sum + item.transaction.amount);
    double totalExpense = widget.transactions
        .where((i) => i.transaction.isExpense)
        .fold(0.0, (sum, item) => sum + item.transaction.amount);

    return SafeArea(
      child: FutureBuilder<User?>(
        future: DatabaseService.auth.checkSession(),
        builder: (context, snapshot) {
          final user = snapshot.data;
          final userName = user?.fullName ?? 'User';

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    CustomAppBar(
                      title: userName,
                      subtitle: _getGreetings(),
                      reverseOrder: true,
                      trailing: CircleAvatar(
                        backgroundColor: Theme.of(
                          context,
                        ).colorScheme.primaryContainer,
                        child: Icon(
                          Icons.person,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Theme.of(context).colorScheme.primary,
                              const Color(0xFF6B94FF),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Theme.of(
                                context,
                              ).colorScheme.primary.withOpacity(0.3),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total Balance',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.8),
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              CurrencyFormat.convertToIdr(totalBalance, 0),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 24),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _buildIncomeExpenseInfo(
                                  Icons.arrow_downward,
                                  'Income',
                                  CurrencyFormat.convertToIdr(totalIncome, 0),
                                ),
                                _buildIncomeExpenseInfo(
                                  Icons.arrow_upward,
                                  'Expense',
                                  CurrencyFormat.convertToIdr(totalExpense, 0),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SliverToBoxAdapter(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      _buildQuickLink(
                        context,
                        'All Transactions',
                        Icons.list_alt_rounded,
                        '/all-transactions',
                      ),
                      const SizedBox(width: 12),
                      _buildQuickLink(
                        context,
                        'Daily Report',
                        Icons.calendar_today_rounded,
                        '/daily-report',
                      ),
                      const SizedBox(width: 12),
                      _buildQuickLink(
                        context,
                        'Analysis',
                        Icons.analytics_rounded,
                        '/analysis',
                      ),
                    ],
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 16)),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Today's Transactions",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: widget.onRefresh,
                        icon: const Icon(Icons.refresh_rounded, size: 20),
                        tooltip: 'Refresh',
                      ),
                      IconButton(
                        onPressed: () {
                          setState(() {
                            _isDescending = !_isDescending;
                          });
                        },
                        icon: AnimatedRotation(
                          duration: const Duration(milliseconds: 300),
                          turns: _isDescending ? 0 : 0.5,
                          child: const Icon(Icons.swap_vert_rounded, size: 20),
                        ),
                        tooltip: _isDescending
                            ? 'Latest First'
                            : 'Oldest First',
                      ),
                    ],
                  ),
                ),
              ),
              sortedTodayTransactions.isEmpty
                  ? SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40),
                        child: Column(
                          children: [
                            Icon(
                              Icons.receipt_long_outlined,
                              size: 64,
                              color: Colors.grey.withOpacity(0.5),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              "No transactions today",
                              style: TextStyle(
                                color: Colors.grey.withOpacity(0.8),
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final transaction = sortedTodayTransactions[index];
                        return Container(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.grey.withOpacity(0.05),
                            ),
                          ),
                          child: ListTile(
                            dense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 0,
                            ),
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color:
                                    (!transaction.transaction.isExpense
                                            ? Colors.green
                                            : Colors.red)
                                        .withOpacity(0.08),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                !transaction.transaction.isExpense
                                    ? Icons.arrow_downward_rounded
                                    : Icons.arrow_upward_rounded,
                                color: !transaction.transaction.isExpense
                                    ? Colors.green
                                    : Colors.red,
                                size: 18,
                              ),
                            ),
                            title: Text(
                              transaction.transaction.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(
                              '${transaction.category.name} | ${DateFormatter.format(transaction.transaction.date, pattern: "HH:mm")}',
                              style: const TextStyle(fontSize: 11),
                            ),
                            trailing: Text(
                              '${!transaction.transaction.isExpense ? '+' : '-'}${CurrencyFormat.convertToIdr(transaction.transaction.amount, 0)}',
                              style: TextStyle(
                                color: !transaction.transaction.isExpense
                                    ? Colors.green
                                    : Colors.red,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        );
                      }, childCount: sortedTodayTransactions.length),
                    ),
              const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildQuickLink(
    BuildContext context,
    String label,
    IconData icon,
    String route,
  ) {
    return InkWell(
      onTap: () async {
        await context.push(route);
        if (widget.onRefresh != null) widget.onRefresh!();
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Theme.of(
            context,
          ).colorScheme.surfaceContainerHighest.withOpacity(0.3),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Theme.of(
              context,
            ).colorScheme.outlineVariant.withOpacity(0.5),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIncomeExpenseInfo(IconData icon, String label, String amount) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              amount,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
