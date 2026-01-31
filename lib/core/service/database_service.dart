import '../database/database.dart';
import 'auth_service.dart';
import 'transaction_service.dart';
import 'category_service.dart';
import 'account_service.dart';
import 'balance_service.dart';

class DatabaseService {
  static final AppDatabase _db = AppDatabase();

  static final AuthService auth = AuthService(_db);
  static final TransactionService transaction = TransactionService(_db);
  static final CategoryService category = CategoryService(_db);
  static final AccountService account = AccountService(_db);
  static final BalanceService balance = BalanceService(_db);

  // Private constructor to prevent instantiation
  DatabaseService._();
}
