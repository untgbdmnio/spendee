import 'package:drift/drift.dart';
import '../database/database.dart';

class CategoryService {
  final AppDatabase _db;

  CategoryService(this._db);

  Future<List<Category>> getAllCategories() {
    return (_db.select(_db.categories)
          ..orderBy([
            (c) => OrderingTerm(expression: c.name, mode: OrderingMode.asc),
          ]))
        .get();
  }

  Future<List<Category>> getCategoriesByType(bool isExpense) {
    return (_db.select(_db.categories)
          ..where((c) => c.isExpense.equals(isExpense))
          ..orderBy([
            (c) => OrderingTerm(expression: c.name, mode: OrderingMode.asc),
          ]))
        .get();
  }

  Future<int> addCategory(CategoriesCompanion category) {
    return _db.into(_db.categories).insert(category);
  }

  Future<bool> updateCategory(Category category) {
    return _db.update(_db.categories).replace(category);
  }

  Future<int> deleteCategory(int id) {
    return (_db.delete(_db.categories)..where((c) => c.id.equals(id))).go();
  }

  // Pre-seed some categories if needed
  Future<void> seedDefaultCategories() async {
    final existing = await getAllCategories();
    if (existing.isEmpty) {
      final defaults = [
        CategoriesCompanion(name: const Value('Food'), icon: const Value('restaurant'), isExpense: const Value(true)),
        CategoriesCompanion(name: const Value('Transport'), icon: const Value('directions_car'), isExpense: const Value(true)),
        CategoriesCompanion(name: const Value('Shopping'), icon: const Value('shopping_bag'), isExpense: const Value(true)),
        CategoriesCompanion(name: const Value('Entertainment'), icon: const Value('movie'), isExpense: const Value(true)),
        CategoriesCompanion(name: const Value('Bills'), icon: const Value('receipt'), isExpense: const Value(true)),
        CategoriesCompanion(name: const Value('Health'), icon: const Value('medical_services'), isExpense: const Value(true)),
        CategoriesCompanion(name: const Value('Salary'), icon: const Value('payments'), isExpense: const Value(false)),
        CategoriesCompanion(name: const Value('Investment'), icon: const Value('trending_up'), isExpense: const Value(false)),
        CategoriesCompanion(name: const Value('Gitf'), icon: const Value('card_giftcard'), isExpense: const Value(false)),
      ];
      for (var cat in defaults) {
        await addCategory(cat);
      }
    }
  }
}
