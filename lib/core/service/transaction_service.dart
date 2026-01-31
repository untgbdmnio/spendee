import 'package:drift/drift.dart';
import '../database/database.dart';

class TransactionWithCategory {
  final Transaction transaction;
  final Category category;

  TransactionWithCategory({
    required this.transaction,
    required this.category,
  });
}

class TransactionService {
  final AppDatabase _db;

  TransactionService(this._db);

  Future<int> addTransaction(TransactionsCompanion transaction) {
    return _db.into(_db.transactions).insert(transaction);
  }

  Future<List<TransactionWithCategory>> getAllTransactions() async {
    final query = _db.select(_db.transactions).join([
      innerJoin(_db.categories, _db.categories.id.equalsExp(_db.transactions.categoryId)),
    ]);

    query.orderBy([OrderingTerm(expression: _db.transactions.date, mode: OrderingMode.desc)]);

    final rows = await query.get();
    return rows.map((row) {
      return TransactionWithCategory(
        transaction: row.readTable(_db.transactions),
        category: row.readTable(_db.categories),
      );
    }).toList();
  }

  Future<List<TransactionWithCategory>> getTodayTransactions() {
    return getTransactionsByDate(DateTime.now());
  }

  Future<List<TransactionWithCategory>> getTransactionsByDate(DateTime date) async {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final query = _db.select(_db.transactions).join([
      innerJoin(_db.categories, _db.categories.id.equalsExp(_db.transactions.categoryId)),
    ]);

    query.where(_db.transactions.date.isBetweenValues(startOfDay, endOfDay));
    query.orderBy([OrderingTerm(expression: _db.transactions.date, mode: OrderingMode.desc)]);

    final rows = await query.get();
    return rows.map((row) {
      return TransactionWithCategory(
        transaction: row.readTable(_db.transactions),
        category: row.readTable(_db.categories),
      );
    }).toList();
  }

  Future<List<TransactionWithCategory>> getTransactionsByType(bool isExpense) async {
    final query = _db.select(_db.transactions).join([
      innerJoin(_db.categories, _db.categories.id.equalsExp(_db.transactions.categoryId)),
    ]);

    query.where(_db.transactions.isExpense.equals(isExpense));

    final rows = await query.get();
    return rows.map((row) {
      return TransactionWithCategory(
        transaction: row.readTable(_db.transactions),
        category: row.readTable(_db.categories),
      );
    }).toList();
  }

  Future<int> deleteTransaction(int id) {
    return (_db.delete(_db.transactions)..where((t) => t.id.equals(id))).go();
  }

  Future<bool> updateTransaction(Transaction transaction) {
    return _db.update(_db.transactions).replace(transaction);
  }
}
