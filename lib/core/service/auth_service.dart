import 'package:drift/drift.dart';
import 'package:spendee/core/service/security_service.dart';
import '../database/database.dart';

class AuthService {
  final AppDatabase _db;
  final SecurityService _security = SecurityService();

  AuthService(this._db);

  Future<int> register(UsersCompanion user) {
    final hashedPassword = _security.hashPassword(user.password.value);
    final securedUser = user.copyWith(password: Value(hashedPassword));

    return _db.into(_db.users).insert(securedUser);
  }

  Future<User?> login(String email, String password) async {
    final hashedPassword = _security.hashPassword(password);

    return (_db.select(_db.users)..where(
          (u) => u.email.equals(email) & u.password.equals(hashedPassword),
        ))
        .getSingleOrNull();
  }

  Future<User?> getUserByEmail(String email) {
    return (_db.select(
      _db.users,
    )..where((u) => u.email.equals(email))).getSingleOrNull();
  }

  Future<void> updateSessionToken(int userId) async {
    final newToken = _security.generateRandomToken();
    await (_db.update(_db.users)..where((u) => u.id.equals(userId))).write(
      UsersCompanion(token: Value(newToken)),
    );
  }

  Future<void> logout(int userId) async {
    await (_db.update(_db.users)..where((u) => u.id.equals(userId))).write(
      const UsersCompanion(token: Value(null)),
    );
  }

  Future<User?> checkSession() async {
    return (_db.select(_db.users)
          ..where((u) => u.token.isNotNull())
          ..limit(1))
        .getSingleOrNull();
  }

  Future<User?> getFirstUser() {
    return (_db.select(_db.users)
          ..orderBy([
            (u) => OrderingTerm(expression: u.id, mode: OrderingMode.asc),
          ])
          ..limit(1))
        .getSingleOrNull();
  }

  Future<bool> updateProfile(UsersCompanion user) {
    return (_db.update(_db.users)..where((u) => u.id.equals(user.id.value)))
        .write(user)
        .then((rows) => rows > 0);
  }
}
