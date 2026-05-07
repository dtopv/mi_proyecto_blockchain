import 'package:isar/isar.dart';

part 'transaction.g.dart';

@collection
class Transaction {
  Id id = Isar.autoIncrement;

  late String idTx;
  late String fromUser;
  late String toUser;
  late double amount;
  late DateTime timestamp;
}