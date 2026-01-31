import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:spendee/core/database/database.dart';
import 'package:spendee/core/service/database_service.dart';
import 'package:spendee/core/service/transaction_service.dart';
import 'package:spendee/utils/formatters.dart';

class AddTransactionSheet extends StatefulWidget {
  final Function(String, double, bool, int) onAdd;
  final TransactionWithCategory? transaction;
  const AddTransactionSheet({super.key, required this.onAdd, this.transaction});

  @override
  State<AddTransactionSheet> createState() => _AddTransactionSheetState();
}

class _AddTransactionSheetState extends State<AddTransactionSheet> {
  final _amountController = TextEditingController();
  final _titleController = TextEditingController();
  bool _isExpense = true;
  List<Category> _categories = [];
  Category? _selectedCategory;
  bool _isLoadingCategories = true;

  @override
  void initState() {
    super.initState();
    if (widget.transaction != null) {
      _amountController.text = widget.transaction!.transaction.amount
          .toString();
      _titleController.text = widget.transaction!.transaction.title;
      _isExpense = widget.transaction!.transaction.isExpense;
      _selectedCategory = widget.transaction!.category;
    }
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    setState(() => _isLoadingCategories = true);
    final cats = await DatabaseService.category.getCategoriesByType(_isExpense);
    setState(() {
      _categories = cats;
      if (widget.transaction != null &&
          widget.transaction!.transaction.isExpense == _isExpense) {
        // Keep the selected category if it's the one from the transaction being edited
        _selectedCategory = _categories.firstWhere(
          (c) => c.id == widget.transaction!.category.id,
          orElse: () => _categories.first,
        );
      } else if (_categories.isNotEmpty) {
        _selectedCategory = _categories.first;
      } else {
        _selectedCategory = null;
      }
      _isLoadingCategories = false;
    });
  }

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'restaurant':
        return Icons.restaurant;
      case 'directions_car':
        return Icons.directions_car;
      case 'shopping_bag':
        return Icons.shopping_bag;
      case 'movie':
        return Icons.movie;
      case 'receipt':
        return Icons.receipt;
      case 'medical_services':
        return Icons.medical_services;
      case 'payments':
        return Icons.payments;
      case 'trending_up':
        return Icons.trending_up;
      case 'card_giftcard':
        return Icons.card_giftcard;
      default:
        return Icons.category;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        left: 20,
        right: 20,
        top: 12,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.transaction == null
                      ? 'New Transaction'
                      : 'Edit Transaction',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: () => context.pop(),
                  icon: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close, size: 20),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Type Selector
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _TypeButton(
                      label: 'Expense',
                      isSelected: _isExpense,
                      activeColor: Colors.red,
                      onTap: () {
                        setState(() => _isExpense = true);
                        _loadCategories();
                      },
                    ),
                  ),
                  Expanded(
                    child: _TypeButton(
                      label: 'Income',
                      isSelected: !_isExpense,
                      activeColor: Colors.green,
                      onTap: () {
                        setState(() => _isExpense = false);
                        _loadCategories();
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            // Amount Input Card
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              decoration: BoxDecoration(
                color: (_isExpense ? Colors.red : Colors.green).withOpacity(
                  0.05,
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: (_isExpense ? Colors.red : Colors.green).withOpacity(
                    0.1,
                  ),
                ),
              ),
              child: Column(
                children: [
                  Text(
                    'Amount',
                    style: TextStyle(
                      color: (_isExpense ? Colors.red : Colors.green)
                          .withOpacity(0.7),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  IntrinsicWidth(
                    child: TextField(
                      controller: _amountController,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: _isExpense ? Colors.red : Colors.green,
                      ),
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        hintText: '0',
                        prefixText: 'Rp ',
                        prefixStyle: TextStyle(
                          fontSize: 20,
                          color: Colors.grey,
                        ),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Description Input
            TextField(
              controller: _titleController,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              decoration: InputDecoration(
                labelText: 'What did you spend on?',
                labelStyle: const TextStyle(color: Colors.grey),
                prefixIcon: Icon(
                  Icons.edit_note_rounded,
                  color: Theme.of(context).primaryColor,
                ),
                filled: true,
                fillColor: Colors.grey.withOpacity(0.05),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.all(20),
              ),
            ),
            const SizedBox(height: 20),
            // Category Dropdown
            const Text(
              'Select Category',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 12),
            _isLoadingCategories
                ? const Center(child: CircularProgressIndicator())
                : _categories.isEmpty
                ? Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.warning_amber_rounded,
                          color: Colors.orange,
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text('Please create a category first'),
                        ),
                        TextButton(
                          onPressed: () =>
                              context.push('/category-transaction'),
                          child: const Text('Add'),
                        ),
                      ],
                    ),
                  )
                : Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButtonFormField<Category>(
                        value: _selectedCategory,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                        ),
                        icon: const Icon(Icons.keyboard_arrow_down_rounded),
                        items: _categories.map((cat) {
                          return DropdownMenuItem(
                            value: cat,
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Theme.of(
                                      context,
                                    ).primaryColor.withOpacity(0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    _getIconData(cat.icon),
                                    size: 18,
                                    color: Theme.of(context).primaryColor,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  cat.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          setState(() => _selectedCategory = val);
                        },
                      ),
                    ),
                  ),
            const SizedBox(height: 24),
            // Submit Button
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  if (_amountController.text.isNotEmpty &&
                      _titleController.text.isNotEmpty &&
                      _selectedCategory != null) {
                    final amount =
                        double.tryParse(_amountController.text) ?? 0.0;
                    widget.onAdd(
                      _titleController.text,
                      amount,
                      _isExpense,
                      _selectedCategory!.id,
                    );
                    if (context.mounted) context.pop();
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  widget.transaction == null
                      ? 'Confirm Transaction'
                      : 'Update Transaction',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _titleController.dispose();
    super.dispose();
  }
}

class _TypeButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color activeColor;
  final VoidCallback onTap;

  const _TypeButton({
    required this.label,
    required this.isSelected,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? activeColor : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: activeColor.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.grey.shade600,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }
}
