import 'package:drift/drift.dart';

class Users extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get fullName => text().withLength(min: 1, max: 100)();
  TextColumn get email => text().unique()();
  TextColumn get password => text()();

  TextColumn get token => text().nullable()();

  TextColumn get phoneNumber => text().nullable()();
  TextColumn get profilePicture => text().nullable()();
  
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}