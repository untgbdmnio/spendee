import 'package:drift/drift.dart';
import '../database/database.dart';

class AccountService {
  final AppDatabase _db;

  AccountService(this._db);

  Future<int> addAccount(AccountsCompanion account) {
    return _db.into(_db.accounts).insert(account);
  }

  Future<List<Account>> getAllAccounts() {
    return _db.select(_db.accounts).get();
  }

  Future<List<Account>> searchAccounts(String query) {
    return (_db.select(
      _db.accounts,
    )..where((t) => t.name.contains(query))).get();
  }

  Future<bool> updateAccount(Account account) {
    return _db.update(_db.accounts).replace(account);
  }

  Future<int> deleteAccount(int id) {
    return (_db.delete(_db.accounts)..where((t) => t.id.equals(id))).go();
  }
}
