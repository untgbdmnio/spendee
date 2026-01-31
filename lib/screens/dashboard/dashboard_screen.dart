import 'package:flutter/material.dart';
import 'package:drift/drift.dart' show Value;
import 'package:spendee/core/service/database_service.dart';
import 'package:spendee/core/service/transaction_service.dart';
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
  late TransactionService _transactionService;
  List<TransactionWithCategory> _transactions = [];
  double _totalBalance = 0.0;

  @override
  void initState() {
    super.initState();
    // Gunakan service singleton dari DatabaseService
    _transactionService = DatabaseService.transaction;
    _refreshTransactions();
  }

  Future<void> _refreshTransactions() async {
    final data = await _transactionService.getAllTransactions();
    final balance = await DatabaseService.balance.calculateTotalBalance();
    if (mounted) {
      setState(() {
        _transactions = data;
        _totalBalance = balance;
      });
    }
  }

  void _addTransaction(
    String title,
    double amount,
    bool isExpense,
    int categoryId,
  ) {
    final newTransaction = TransactionsCompanion(
      title: Value(title),
      amount: Value(amount),
      categoryId: Value(categoryId),
      isExpense: Value(isExpense),
      date: Value(DateTime.now()),
    );

    _transactionService.addTransaction(newTransaction).then((_) {
      _refreshTransactions();
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      HomeTab(
        transactions: _transactions,
        totalBalance: _totalBalance,
        onRefresh: _refreshTransactions,
      ),
      const AccountsScreen(),
      StatsScreen(transactions: _transactions, onRefresh: _refreshTransactions),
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
