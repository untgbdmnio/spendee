import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:spendee/core/database/database.dart';
import 'package:spendee/core/service/database_service.dart';
import 'package:spendee/core/service/transaction_service.dart';
import 'package:spendee/utils/formatters.dart';
import 'package:spendee/widgets/add_transaction_sheet.dart';

class AllTransactionsScreen extends StatefulWidget {
  const AllTransactionsScreen({super.key});

  @override
  State<AllTransactionsScreen> createState() => _AllTransactionsScreenState();
}

class _AllTransactionsScreenState extends State<AllTransactionsScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<TransactionWithCategory> _allTransactions = [];
  List<TransactionWithCategory> _filteredTransactions = [];
  bool _isLoading = true;
  String? _filterType; // 'all', 'income', 'expense'
  DateTimeRange? _dateRange;

  @override
  void initState() {
    super.initState();
    _loadTransactions();
    _searchController.addListener(_applyFilters);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadTransactions() async {
    setState(() => _isLoading = true);
    final data = await DatabaseService.transaction.getAllTransactions();
    setState(() {
      _allTransactions = data;
      _applyFilters();
      _isLoading = false;
    });
  }

  void _applyFilters() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredTransactions = _allTransactions.where((t) {
        // Title Filter
        bool titleMatch = t.transaction.title.toLowerCase().contains(query);

        // Type Filter
        bool typeMatch = true;
        if (_filterType == 'income') typeMatch = !t.transaction.isExpense;
        if (_filterType == 'expense') typeMatch = t.transaction.isExpense;

        // Date Filter
        bool dateMatch = true;
        if (_dateRange != null) {
          dateMatch =
              t.transaction.date.isAfter(
                _dateRange!.start.subtract(const Duration(seconds: 1)),
              ) &&
              t.transaction.date.isBefore(_dateRange!.end.add(const Duration(days: 1)));
        }

        return titleMatch && typeMatch && dateMatch;
      }).toList();
    });
  }

  Future<void> _selectDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDateRange: _dateRange,
    );
    if (picked != null) {
      setState(() {
        _dateRange = picked;
        _applyFilters();
      });
    }
  }

  void _editTransaction(TransactionWithCategory transactionContent) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddTransactionSheet(
        transaction: transactionContent,
        onAdd: (title, amount, isExpense, categoryId) {
          final updatedTransaction = transactionContent.transaction.copyWith(
            title: title,
            amount: amount,
            isExpense: isExpense,
            categoryId: categoryId,
          );
          DatabaseService.transaction.updateTransaction(updatedTransaction).then((_) {
            if (context.mounted) {
              Navigator.pop(context); // Close the detail BottomSheet
              _loadTransactions();
            }
          });
        },
      ),
    );
  }

  void _deleteTransaction(int id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Transaction'),
        content: const Text('Are you sure you want to delete this transaction?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              DatabaseService.transaction.deleteTransaction(id).then((_) {
                Navigator.pop(context); // Close dialog
                Navigator.pop(context); // Close bottom sheet
                _loadTransactions();
              });
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showTransactionDetail(TransactionWithCategory transaction) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Transaction Detail',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                Row(
                  children: [
                    IconButton(
                      onPressed: () => _editTransaction(transaction),
                      icon: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.edit_rounded, size: 20, color: Colors.blue),
                      ),
                    ),
                    IconButton(
                      onPressed: () => _deleteTransaction(transaction.transaction.id),
                      icon: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.delete_rounded, size: 20, color: Colors.red),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildDetailCard(transaction),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailCard(TransactionWithCategory transaction) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          _buildDetailRow('Title', transaction.transaction.title, Icons.description_outlined),
          const Divider(height: 32),
          _buildDetailRow(
            'Amount',
            '${transaction.transaction.isExpense ? '-' : '+'}${CurrencyFormat.convertToIdr(transaction.transaction.amount, 0)}',
            Icons.payments_outlined,
            valueColor: transaction.transaction.isExpense ? Colors.red : Colors.green,
          ),
          const Divider(height: 32),
          _buildDetailRow(
            'Category',
            transaction.category.name,
            Icons.category_outlined,
          ),
          const Divider(height: 32),
          _buildDetailRow(
            'Date',
            DateFormatter.format(transaction.transaction.date, pattern: "EEEE, dd MMMM yyyy"),
            Icons.calendar_today_outlined,
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon, {Color? valueColor}) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: valueColor,
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Transactions', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Theme.of(context).colorScheme.onSurface,
      ),
      body: Column(
        children: [
          _buildSearchAndFilter(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredTransactions.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                        itemCount: _filteredTransactions.length,
                        itemBuilder: (context, index) {
                          final t = _filteredTransactions[index];
                          return _buildTransactionItem(t);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionItem(TransactionWithCategory t) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withOpacity(0.05)),
      ),
      child: ListTile(
        onTap: () => _showTransactionDetail(t),
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: (t.transaction.isExpense ? Colors.red : Colors.green).withOpacity(0.08),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            t.transaction.isExpense ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
            color: t.transaction.isExpense ? Colors.red : Colors.green,
            size: 18,
          ),
        ),
        title: Text(
          t.transaction.title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Row(
          children: [
            Text(
              t.category.name,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
            ),
            const SizedBox(width: 8),
            Container(width: 3, height: 3, decoration: const BoxDecoration(color: Colors.grey, shape: BoxShape.circle)),
            const SizedBox(width: 8),
            Text(
              DateFormatter.format(t.transaction.date, pattern: "dd MMM"),
              style: TextStyle(color: Colors.grey.shade400, fontSize: 11),
            ),
          ],
        ),
        trailing: Text(
          '${t.transaction.isExpense ? '-' : '+'}${CurrencyFormat.convertToIdr(t.transaction.amount, 0)}',
          style: TextStyle(
            color: t.transaction.isExpense ? Colors.red : Colors.green,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildSearchAndFilter() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search transactions...',
              hintStyle: const TextStyle(color: Colors.grey),
              prefixIcon: const Icon(Icons.search_rounded, color: Colors.grey),
              filled: true,
              fillColor: Colors.grey.withOpacity(0.05),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildCompactFilter('All', null),
                      _buildCompactFilter('Income', 'income'),
                      _buildCompactFilter('Expense', 'expense'),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: _selectDateRange,
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _dateRange != null
                        ? Theme.of(context).primaryColor.withOpacity(0.1)
                        : Colors.grey.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _dateRange != null
                          ? Theme.of(context).primaryColor
                          : Colors.transparent,
                    ),
                  ),
                  child: Icon(
                    Icons.calendar_month_rounded,
                    size: 20,
                    color: _dateRange != null ? Theme.of(context).primaryColor : Colors.grey,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCompactFilter(String label, String? type) {
    bool isSelected = _filterType == type;
    return GestureDetector(
      onTap: () => setState(() {
        _filterType = type;
        _applyFilters();
      }),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Theme.of(context).primaryColor : Colors.grey.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey.shade600,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off_rounded, size: 80, color: Colors.grey.shade200),
          const SizedBox(height: 16),
          const Text(
            'No transactions found',
            style: TextStyle(color: Colors.grey, fontSize: 16, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
