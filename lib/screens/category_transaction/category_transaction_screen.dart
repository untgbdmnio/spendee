import 'package:flutter/material.dart';
import 'package:drift/drift.dart' show Value;
import 'package:spendee/core/database/database.dart';
import 'package:spendee/core/service/database_service.dart';

class CategoryTransactionScreen extends StatefulWidget {
  const CategoryTransactionScreen({super.key});

  @override
  State<CategoryTransactionScreen> createState() => _CategoryTransactionScreenState();
}

class _CategoryTransactionScreenState extends State<CategoryTransactionScreen> {
  List<Category> _categories = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    setState(() => _isLoading = true);
    final data = await DatabaseService.category.getAllCategories();
    
    // Seed default categories if empty
    if (data.isEmpty) {
      await DatabaseService.category.seedDefaultCategories();
      final seededData = await DatabaseService.category.getAllCategories();
      setState(() {
        _categories = seededData;
        _isLoading = false;
      });
    } else {
      setState(() {
        _categories = data;
        _isLoading = false;
      });
    }
  }

  void _showAddCategorySheet({Category? existingCategory}) {
    final nameController = TextEditingController(text: existingCategory?.name);
    bool isExpense = existingCategory?.isExpense ?? true;
    String selectedIcon = existingCategory?.icon ?? 'category';

    final List<Map<String, dynamic>> availableIcons = [
      {'name': 'restaurant', 'icon': Icons.restaurant},
      {'name': 'directions_car', 'icon': Icons.directions_car},
      {'name': 'shopping_bag', 'icon': Icons.shopping_bag},
      {'name': 'movie', 'icon': Icons.movie},
      {'name': 'receipt', 'icon': Icons.receipt},
      {'name': 'medical_services', 'icon': Icons.medical_services},
      {'name': 'payments', 'icon': Icons.payments},
      {'name': 'trending_up', 'icon': Icons.trending_up},
      {'name': 'card_giftcard', 'icon': Icons.card_giftcard},
      {'name': 'home', 'icon': Icons.home},
      {'name': 'school', 'icon': Icons.school},
      {'name': 'fitness_center', 'icon': Icons.fitness_center},
      {'name': 'travel_explore', 'icon': Icons.travel_explore},
      {'name': 'health_and_safety', 'icon': Icons.health_and_safety},
      {'name': 'savings', 'icon': Icons.savings},
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
            left: 24,
            right: 24,
            top: 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                existingCategory == null ? 'Add Category' : 'Edit Category',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: 'Category Name',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Type', style: TextStyle(fontWeight: FontWeight.bold)),
              Row(
                children: [
                  Expanded(
                    child: RadioListTile<bool>(
                      title: const Text('Expense'),
                      value: true,
                      groupValue: isExpense,
                      onChanged: (val) => setModalState(() => isExpense = val!),
                    ),
                  ),
                  Expanded(
                    child: RadioListTile<bool>(
                      title: const Text('Income'),
                      value: false,
                      groupValue: isExpense,
                      onChanged: (val) => setModalState(() => isExpense = val!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text('Icon', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              SizedBox(
                height: 60,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: availableIcons.length,
                  itemBuilder: (context, index) {
                    final item = availableIcons[index];
                    final isSelected = selectedIcon == item['name'];
                    return GestureDetector(
                      onTap: () => setModalState(() => selectedIcon = item['name']),
                      child: Container(
                        margin: const EdgeInsets.only(right: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isSelected ? Theme.of(context).primaryColor : Colors.grey.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          item['icon'],
                          color: isSelected ? Colors.white : Colors.grey,
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () async {
                    if (nameController.text.isEmpty) return;

                    if (existingCategory == null) {
                      await DatabaseService.category.addCategory(
                        CategoriesCompanion(
                          name: Value(nameController.text),
                          isExpense: Value(isExpense),
                          icon: Value(selectedIcon),
                        ),
                      );
                    } else {
                      await DatabaseService.category.updateCategory(
                        Category(
                          id: existingCategory.id,
                          name: nameController.text,
                          isExpense: isExpense,
                          icon: selectedIcon,
                          createdAt: existingCategory.createdAt,
                        ),
                      );
                    }
                    if (context.mounted) Navigator.pop(context);
                    _loadCategories();
                  },
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(existingCategory == null ? 'Create' : 'Save Changes'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _deleteCategory(int id) async {
    await DatabaseService.category.deleteCategory(id);
    _loadCategories();
  }

  IconData _getIconData(String name) {
    switch (name) {
      case 'restaurant': return Icons.restaurant;
      case 'directions_car': return Icons.directions_car;
      case 'shopping_bag': return Icons.shopping_bag;
      case 'movie': return Icons.movie;
      case 'receipt': return Icons.receipt;
      case 'medical_services': return Icons.medical_services;
      case 'payments': return Icons.payments;
      case 'trending_up': return Icons.trending_up;
      case 'card_giftcard': return Icons.card_giftcard;
      case 'home': return Icons.home;
      case 'school': return Icons.school;
      case 'fitness_center': return Icons.fitness_center;
      case 'travel_explore': return Icons.travel_explore;
      case 'health_and_safety': return Icons.health_and_safety;
      case 'savings': return Icons.savings;
      default: return Icons.category;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaction Categories'),
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _categories.isEmpty
              ? const Center(child: Text('No categories yet.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _categories.length,
                  itemBuilder: (context, index) {
                    final category = _categories[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                          child: Icon(_getIconData(category.icon), color: Theme.of(context).primaryColor),
                        ),
                        title: Text(category.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(category.isExpense ? 'Expense' : 'Income'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit_outlined, size: 20),
                              onPressed: () => _showAddCategorySheet(existingCategory: category),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, size: 20, color: Colors.red),
                              onPressed: () => _deleteCategory(category.id),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddCategorySheet(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
