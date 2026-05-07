import 'package:isar/isar.dart';

part 'loan.g.dart';

@collection
class Loan {
  Id id = Isar.autoIncrement;

  late double amount;
  late DateTime createdAt;

  late int userId; // 🔗 relación con usuario
}