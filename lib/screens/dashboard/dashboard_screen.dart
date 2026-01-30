import 'package:flutter/material.dart';
import '../../core/database/database.dart';
import '../../widgets/main_navigation_bar.dart';
import '../../widgets/add_transaction_sheet.dart';
import 'accounts_screen.dart';
import 'stats_screen.dart';
import 'profile_screen.dart';
import 'widgets/home_tab.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;
  
  final List<Transaction> _transactions = [
    Transaction(id: 1, userId: 1, title: 'Salary', amount: 2500, category: 'Income', date: DateTime.now(), isExpense: false),
    Transaction(id: 2, userId: 1, title: 'Grocery Shopping', amount: 120, category: 'Food', date: DateTime.now().subtract(const Duration(hours: 2)), isExpense: true),
    Transaction(id: 3, userId: 1, title: 'Freelance Project', amount: 500, category: 'Income', date: DateTime.now().subtract(const Duration(days: 1)), isExpense: false),
  ];

  void _addTransaction(String title, double amount, bool isIncome) {
    setState(() {
      _transactions.insert(0, Transaction(
        id: _transactions.length + 1,
        userId: 1,
        title: title,
        amount: amount,
        category: isIncome ? 'Income' : 'General',
        date: DateTime.now(),
        isExpense: !isIncome,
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
      bottomNavigationBar: MainNavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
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
