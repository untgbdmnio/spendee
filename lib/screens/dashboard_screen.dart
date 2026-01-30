import 'package:flutter/material.dart';
import 'accounts_screen.dart';
import 'stats_screen.dart';
import 'profile_screen.dart';

class Transaction {
  final String title;
  final double amount;
  final bool isIncome;
  final DateTime date;

  Transaction({required this.title, required this.amount, required this.isIncome, required this.date});
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;
  
  final List<Transaction> _transactions = [
    Transaction(title: 'Salary', amount: 2500, isIncome: true, date: DateTime.now()),
    Transaction(title: 'Grocery Shopping', amount: 120, isIncome: false, date: DateTime.now().subtract(const Duration(hours: 2))),
    Transaction(title: 'Freelance Project', amount: 500, isIncome: true, date: DateTime.now().subtract(const Duration(days: 1))),
  ];

  void _addTransaction(String title, double amount, bool isIncome) {
    setState(() {
      _transactions.insert(0, Transaction(
        title: title,
        amount: amount,
        isIncome: isIncome,
        date: DateTime.now(),
      ));
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      HomeTab(transactions: _transactions),
      const AccountsScreen(),
      const StatsScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: screens[_selectedIndex],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.wallet_rounded), label: 'Accounts'),
          NavigationDestination(icon: Icon(Icons.pie_chart_rounded), label: 'Stats'),
          NavigationDestination(icon: Icon(Icons.person_rounded), label: 'Profile'),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTransactionSheet(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddTransactionSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddTransactionSheet(onAdd: _addTransaction),
    );
  }
}

class HomeTab extends StatelessWidget {
  final List<Transaction> transactions;

  const HomeTab({super.key, required this.transactions});

  @override
  Widget build(BuildContext context) {
    double totalBalance = transactions.fold(0.0, (sum, item) => item.isIncome ? sum + item.amount : sum - item.amount);
    double totalIncome = transactions.where((i) => i.isIncome).fold(0.0, (sum, item) => sum + item.amount);
    double totalExpense = transactions.where((i) => !i.isIncome).fold(0.0, (sum, item) => sum + item.amount);

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                   Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Good Morning,',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                            ),
                          ),
                          Text(
                            'User',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      CircleAvatar(
                        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                        child: Icon(Icons.person, color: Theme.of(context).colorScheme.primary),
                      ),
                    ],
                   ),
                   const SizedBox(height: 30),
                   Container(
                     width: double.infinity,
                     padding: const EdgeInsets.all(24),
                     decoration: BoxDecoration(
                       gradient: LinearGradient(
                         colors: [
                           Theme.of(context).colorScheme.primary,
                           const Color(0xFF00BFA6),
                         ],
                         begin: Alignment.topLeft,
                         end: Alignment.bottomRight,
                       ),
                       borderRadius: BorderRadius.circular(24),
                       boxShadow: [
                         BoxShadow(
                           color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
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
                             _buildIncomeExpenseInfo(Icons.arrow_downward, 'Income', '\$${totalIncome.toStringAsFixed(0)}'),
                             _buildIncomeExpenseInfo(Icons.arrow_upward, 'Expense', '\$${totalExpense.toStringAsFixed(0)}'),
                           ],
                         ),
                       ],
                     ),
                   ),
                ],
              ),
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
                    backgroundColor: transaction.isIncome
                        ? Colors.green.withOpacity(0.1) 
                        : Colors.red.withOpacity(0.1),
                    child: Icon(
                      transaction.isIncome ? Icons.arrow_downward : Icons.arrow_upward,
                      color: transaction.isIncome ? Colors.green : Colors.red,
                    ),
                  ),
                  title: Text(transaction.title),
                  subtitle: Text("${transaction.date.day}/${transaction.date.month} ${transaction.date.hour}:${transaction.date.minute}"),
                  trailing: Text(
                    '${transaction.isIncome ? '+' : '-'}\$${transaction.amount.toStringAsFixed(0)}',
                    style: TextStyle(
                      color: transaction.isIncome ? Colors.green : Colors.red,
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
              style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12),
            ),
            Text(
              amount,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ],
        ),
      ],
    );
  }
}

class AddTransactionSheet extends StatefulWidget {
  final Function(String, double, bool) onAdd;
  const AddTransactionSheet({super.key, required this.onAdd});

  @override
  State<AddTransactionSheet> createState() => _AddTransactionSheetState();
}

class _AddTransactionSheetState extends State<AddTransactionSheet> {
  final _amountController = TextEditingController();
  final _titleController = TextEditingController();
  bool _isIncome = true;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
           Text(
             'Add Transaction',
             style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
             textAlign: TextAlign.center,
           ),
           const SizedBox(height: 24),
           Row(
             children: [
               Expanded(
                 child: ChoiceChip(
                   label: const Text('Income'),
                   selected: _isIncome,
                   selectedColor: Colors.green.withOpacity(0.2),
                   onSelected: (selected) => setState(() => _isIncome = true),
                   labelStyle: TextStyle(color: _isIncome ? Colors.green : null),
                 ),
               ),
               const SizedBox(width: 10),
               Expanded(
                 child: ChoiceChip(
                   label: const Text('Expense'),
                   selected: !_isIncome,
                   selectedColor: Colors.red.withOpacity(0.2),
                   onSelected: (selected) => setState(() => _isIncome = false),
                   labelStyle: TextStyle(color: !_isIncome ? Colors.red : null),
                 ),
               ),
             ],
           ),
           const SizedBox(height: 20),
           TextField(
             controller: _amountController,
             decoration: InputDecoration(
               hintText: 'Amount',
               prefixIcon: const Icon(Icons.attach_money),
               border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
               filled: true,
             ),
             keyboardType: TextInputType.number,
           ),
           const SizedBox(height: 16),
           TextField(
             controller: _titleController,
             decoration: InputDecoration(
               hintText: 'Description',
               prefixIcon: const Icon(Icons.description),
               border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
               filled: true,
             ),
           ),
           const SizedBox(height: 24),
           ElevatedButton(
             onPressed: () {
               if (_amountController.text.isNotEmpty && _titleController.text.isNotEmpty) {
                 final amount = double.tryParse(_amountController.text) ?? 0.0;
                 widget.onAdd(_titleController.text, amount, _isIncome);
                 Navigator.pop(context);
               }
             },
             style: ElevatedButton.styleFrom(
               padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white, 
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
             ),
             child: const Text('Add Transaction'),
           ),
           SizedBox(height: MediaQuery.of(context).viewInsets.bottom + 24),
        ],
      ),
    );
  }
}
