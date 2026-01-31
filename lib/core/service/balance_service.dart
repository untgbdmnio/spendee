import 'package:drift/drift.dart';
import '../database/database.dart';

class BalanceService {
  final AppDatabase _db;

  BalanceService(this._db);

  Future<double> getBaseBalance() async {
    final entry = await (_db.select(_db.balances)..limit(1)).getSingleOrNull();
    return entry?.amount ?? 0.0;
  }

  Future<void> updateBaseBalance(double amount) async {
    final entry = await (_db.select(_db.balances)..limit(1)).getSingleOrNull();
    if (entry == null) {
      await _db
          .into(_db.balances)
          .insert(BalancesCompanion.insert(amount: Value(amount)));
    } else {
      await (_db.update(_db.balances)..where((t) => t.id.equals(entry.id)))
          .write(BalancesCompanion(amount: Value(amount)));
    }
  }

  Future<double> calculateTotalBalance() async {
    final baseBalance = await getBaseBalance();

    // Sum balances from all specific accounts
    final accounts = await _db.select(_db.accounts).get();
    double accountsTotal = accounts.fold(0, (sum, acc) => sum + acc.balance);

    final transactions = await _db.select(_db.transactions).get();
    double totalIncome = 0;
    double totalExpense = 0;

    for (var t in transactions) {
      if (t.isExpense) {
        totalExpense += t.amount;
      } else {
        totalIncome += t.amount;
      }
    }

    return baseBalance + accountsTotal + totalIncome - totalExpense;
  }
}
