import 'package:flutter/material.dart';
import 'package:spendee/core/database/database.dart';
import 'package:spendee/core/service/database_service.dart';
import '../../../widgets/custom_app_bar.dart';

class HomeTab extends StatelessWidget {
  final List<Transaction> transactions;

  const HomeTab({super.key, required this.transactions});

  @override
  Widget build(BuildContext context) {
    double totalBalance = transactions.fold(
      0.0,
      (sum, item) => !item.isExpense ? sum + item.amount : sum - item.amount,
    );
    double totalIncome = transactions
        .where((i) => !i.isExpense)
        .fold(0.0, (sum, item) => sum + item.amount);
    double totalExpense = transactions
        .where((i) => i.isExpense)
        .fold(0.0, (sum, item) => sum + item.amount);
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
                      subtitle: 'Good Morning,',
                      reverseOrder: true,
                      trailing: CircleAvatar(
                        backgroundColor:
                            Theme.of(context).colorScheme.primaryContainer,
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
                              color: Theme.of(context)
                                  .colorScheme
                                  .primary
                                  .withOpacity(0.3),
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
                              '\$${totalBalance.toStringAsFixed(2)}',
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
                                  '\$${totalIncome.toStringAsFixed(0)}',
                                ),
                                _buildIncomeExpenseInfo(
                                  Icons.arrow_upward,
                                  'Expense',
                                  '\$${totalExpense.toStringAsFixed(0)}',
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
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                sliver: SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(
                      'Recent Transactions',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                ),
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final transaction = transactions[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: !transaction.isExpense
                            ? Colors.green.withOpacity(0.1)
                            : Colors.red.withOpacity(0.1),
                        child: Icon(
                          !transaction.isExpense
                              ? Icons.arrow_downward
                              : Icons.arrow_upward,
                          color:
                              !transaction.isExpense ? Colors.green : Colors.red,
                        ),
                      ),
                      title: Text(transaction.title),
                      subtitle: Text(
                        "${transaction.date.day}/${transaction.date.month} ${transaction.date.hour}:${transaction.date.minute}",
                      ),
                      trailing: Text(
                        '${!transaction.isExpense ? '+' : '-'}\$${transaction.amount.toStringAsFixed(0)}',
                        style: TextStyle(
                          color:
                              !transaction.isExpense ? Colors.green : Colors.red,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    );
                  },
                  childCount: transactions.length,
                ),
              ),
              const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
            ],
          );
        },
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
