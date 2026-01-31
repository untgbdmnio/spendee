import 'package:drift/drift.dart';

class Balances extends Table {
  IntColumn get id => integer().autoIncrement()();
  RealColumn get amount => real().withDefault(const Constant(0.0))();
}
