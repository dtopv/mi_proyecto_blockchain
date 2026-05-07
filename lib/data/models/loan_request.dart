import 'package:isar/isar.dart';

part 'loan_request.g.dart';

@collection
class LoanRequest {
  Id id = Isar.autoIncrement;

  late String idRequest;
  late String userId;
  late double amount;
  late bool approved;
  late DateTime createdAt;
}