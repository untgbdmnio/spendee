import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqlite3/sqlite3.dart';
import 'package:sqlite3_flutter_libs/sqlite3_flutter_libs.dart';

import 'tables/users.dart';
import 'tables/transactions.dart';
import 'tables/categories.dart';
import 'tables/accounts.dart';
import 'tables/balances.dart';

part 'database.g.dart';

@DriftDatabase(tables: [Users, Transactions, Categories, Accounts, Balances])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 4; // Added Accounts and Balances tables
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    // Menggunakan sqflite sebagai alternatif path_provider yang bermasalah
    final dbPath = await sqflite.getDatabasesPath();
    final file = File(p.join(dbPath, 'spendee_db.sqlite'));

    if (Platform.isAndroid) {
      // Workaround jika folder belum ada
      final dir = Directory(dbPath);
      if (!(await dir.exists())) {
        await dir.create(recursive: true);
      }
    }

    // Setup temporary directory untuk sqlite
    final cacheDir = await sqflite
        .getDatabasesPath(); // Gunakan folder yang sama untuk temp sementara
    sqlite3.tempDirectory = cacheDir;

    return NativeDatabase.createInBackground(file);
  });
}
