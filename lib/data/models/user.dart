import 'package:isar/isar.dart';

part 'user.g.dart';

@collection
class User {
  Id id = Isar.autoIncrement;

  late String uuid = "";
  late String name = "Sin nombre";
  late String username = "";
  late String password = "";
  late double balance = 0.0;
}
