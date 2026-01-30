import 'package:drift/drift.dart';
import '../database/database.dart';

class TransactionService {
  final AppDatabase _db;

  TransactionService(this._db);

  // Add transaction (income or expense)
  Future<int> addTransaction(TransactionsCompanion transaction) {
    return _db.into(_db.transactions).insert(transaction);
  }

  // Get all transactions for a user
  Future<List<Transaction>> getTransactions(int userId) {
    return (_db.select(_db.transactions)..where((t) => t.userId.equals(userId))).get();
  }

  // Get transactions by type (income/expense)
  Future<List<Transaction>> getTransactionsByType(int userId, bool isExpense) {
    return (_db.select(_db.transactions)
          ..where((t) => t.userId.equals(userId) & t.isExpense.equals(isExpense)))
        .get();
  }

  // Delete transaction
  Future<int> deleteTransaction(int id) {
    return (_db.delete(_db.transactions)..where((t) => t.id.equals(id))).go();
  }
}
