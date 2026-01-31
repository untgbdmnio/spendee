import 'package:drift/drift.dart';
import '../database/database.dart';

class TransactionService {
  final AppDatabase _db;

  TransactionService(this._db);

  Future<int> addTransaction(TransactionsCompanion transaction) {
    return _db.into(_db.transactions).insert(transaction);
  }

  Future<List<Transaction>> getAllTransactions() {
    return (_db.select(_db.transactions)
          ..orderBy([
            (t) => OrderingTerm(expression: t.date, mode: OrderingMode.desc),
          ]))
        .get();
  }

  Future<List<Transaction>> getTodayTransactions() {
    return getTransactionsByDate(DateTime.now());
  }

  Future<List<Transaction>> getTransactionsByDate(DateTime date) {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    return (_db.select(_db.transactions)
          ..where((t) => t.date.isBetweenValues(startOfDay, endOfDay))
          ..orderBy([
            (t) => OrderingTerm(expression: t.date, mode: OrderingMode.desc),
          ]))
        .get();
  }

  Future<List<Transaction>> getTransactionsByType(bool isExpense) {
    return (_db.select(
      _db.transactions,
    )..where((t) => t.isExpense.equals(isExpense))).get();
  }

  Future<int> deleteTransaction(int id) {
    return (_db.delete(_db.transactions)..where((t) => t.id.equals(id))).go();
  }

  Future<bool> updateTransaction(Transaction transaction) {
    return _db.update(_db.transactions).replace(transaction);
  }
}
