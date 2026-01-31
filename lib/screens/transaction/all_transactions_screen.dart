import 'package:flutter/material.dart';
import 'package:spendee/core/service/database_service.dart';
import 'package:spendee/core/service/transaction_service.dart';
import 'package:spendee/utils/formatters.dart';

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
      firstDate: DateTime(2000), // Diperluas ke tahun 2000
      lastDate: DateTime(2100), // Diperluas ke tahun 2100
      initialDateRange: _dateRange,
    );
    if (picked != null) {
      setState(() {
        _dateRange = picked;
        _applyFilters();
      });
    }
  }

  void _showTransactionDetail(TransactionWithCategory transaction) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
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
                Text(
                  'Transaction Detail',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildDetailItem(
              context,
              'Title',
              transaction.transaction.title,
              Icons.description_outlined,
            ),
            _buildDetailItem(
              context,
              'Amount',
              '${transaction.transaction.isExpense ? '-' : '+'}${CurrencyFormat.convertToIdr(transaction.transaction.amount, 0)}',
              Icons.payments_outlined,
              valueColor: transaction.transaction.isExpense ? Colors.red : Colors.green,
            ),
            _buildDetailItem(
              context,
              'Type',
              transaction.transaction.isExpense ? 'Expense' : 'Income',
              transaction.transaction.isExpense
                  ? Icons.arrow_upward_rounded
                  : Icons.arrow_downward_rounded,
            ),
            _buildDetailItem(
              context,
              'Category',
              transaction.category.name,
              Icons.category_outlined,
            ),
            _buildDetailItem(
              context,
              'Date',
              DateFormatter.format(
                transaction.transaction.date,
                pattern: "EEEE, dd MMMM yyyy",
              ),
              Icons.calendar_today_outlined,
            ),
            _buildDetailItem(
              context,
              'Time',
              DateFormatter.format(transaction.transaction.date, pattern: "HH:mm"),
              Icons.access_time_outlined,
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('All Transactions'), elevation: 0),
      body: Column(
        children: [
          _buildSearchAndFilter(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredTransactions.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _filteredTransactions.length,
                    itemBuilder: (context, index) {
                      final transaction = _filteredTransactions[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(color: Colors.grey.withOpacity(0.1)),
                        ),
                        child: ListTile(
                          onTap: () => _showTransactionDetail(transaction),
                          contentPadding: const EdgeInsets.all(12),
                          leading: CircleAvatar(
                            backgroundColor: !transaction.transaction.isExpense
                                ? Colors.green.withOpacity(0.1)
                                : Colors.red.withOpacity(0.1),
                            child: Icon(
                              !transaction.transaction.isExpense
                                  ? Icons.arrow_downward
                                  : Icons.arrow_upward,
                              color: !transaction.transaction.isExpense
                                  ? Colors.green
                                  : Colors.red,
                            ),
                          ),
                          title: Text(
                            transaction.transaction.title,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(transaction.category.name),
                              Text(
                                DateFormatter.format(
                                  transaction.transaction.date,
                                  pattern: "dd MMM yyyy, HH:mm",
                                ),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                          trailing: Text(
                            '${!transaction.transaction.isExpense ? '+' : '-'}${CurrencyFormat.convertToIdr(transaction.transaction.amount, 0)}',
                            style: TextStyle(
                              color: !transaction.transaction.isExpense
                                  ? Colors.green
                                  : Colors.red,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilter() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      decoration: BoxDecoration(
        color: Theme.of(context).appBarTheme.backgroundColor,
      ),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search transactions...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () => _searchController.clear(),
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Theme.of(
                context,
              ).colorScheme.surfaceContainerHighest.withOpacity(0.3),
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip('All', null),
                      const SizedBox(width: 8),
                      _buildFilterChip('Income', 'income'),
                      const SizedBox(width: 8),
                      _buildFilterChip('Expense', 'expense'),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _buildDateFilterIcon(),
            ],
          ),
          if (_dateRange != null) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Chip(
                label: Text(
                  '${DateFormatter.format(_dateRange!.start, pattern: 'dd MMM')} - ${DateFormatter.format(_dateRange!.end, pattern: 'dd MMM yyyy')}',
                  style: const TextStyle(fontSize: 12),
                ),
                backgroundColor: Theme.of(
                  context,
                ).colorScheme.primaryContainer.withOpacity(0.3),
                onDeleted: () {
                  setState(() {
                    _dateRange = null;
                    _applyFilters();
                  });
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String? type) {
    final isSelected =
        _filterType == type || (_filterType == null && type == null);
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() => _filterType = type);
        _applyFilters();
      },
      selectedColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
      checkmarkColor: Theme.of(context).colorScheme.primary,
      labelStyle: TextStyle(
        color: isSelected
            ? Theme.of(context).colorScheme.primary
            : Theme.of(context).colorScheme.onSurface,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected
              ? Theme.of(context).colorScheme.primary
              : Colors.grey.withOpacity(0.2),
        ),
      ),
    );
  }

  Widget _buildDateFilterIcon() {
    return InkWell(
      onTap: _selectDateRange,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: _dateRange != null
              ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
              : Theme.of(
                  context,
                ).colorScheme.surfaceContainerHighest.withOpacity(0.3),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _dateRange != null
                ? Theme.of(context).colorScheme.primary
                : Colors.transparent,
          ),
        ),
        child: Icon(
          Icons.calendar_month,
          size: 20,
          color: _dateRange != null
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  Widget _buildDetailItem(
    BuildContext context,
    String label,
    String value,
    IconData icon, {
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              size: 20,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: valueColor ?? Theme.of(context).colorScheme.onSurface,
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
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off_rounded, size: 80, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            'No transactions found',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 18),
          ),
          if (_filterType != null ||
              _dateRange != null ||
              _searchController.text.isNotEmpty)
            TextButton(
              onPressed: () {
                setState(() {
                  _filterType = null;
                  _dateRange = null;
                  _searchController.clear();
                });
                _applyFilters();
              },
              child: const Text('Clear all filters'),
            ),
        ],
      ),
    );
  }
}
