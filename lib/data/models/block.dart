import 'package:isar/isar.dart';

part 'block.g.dart';

@collection
class Block {
  Id id = Isar.autoIncrement;

  late int index;
  late String previousHash;
  late String hash;
  late String data; // JSON de transacciones
  late DateTime timestamp;
}