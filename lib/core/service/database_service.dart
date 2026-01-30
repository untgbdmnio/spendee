import '../database/database.dart';
import 'auth_service.dart';
import 'transaction_service.dart';

class DatabaseService {
  static final AppDatabase _db = AppDatabase();
  
  static final AuthService auth = AuthService(_db);
  static final TransactionService transaction = TransactionService(_db);

  // Private constructor to prevent instantiation
  DatabaseService._();
}
