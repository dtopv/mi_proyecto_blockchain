import 'package:uuid/uuid.dart';
import '../data/datasources/local/isar_service.dart';
import '../data/models/user.dart';
import '../data/models/transaction.dart';
import 'blockchain_service.dart';

class TransactionService {
  static Future<void> transfer({
    required User from,
    required User to,
    required double amount,
  }) async {
    // 🔒 VALIDACIONES
    if (from.uuid == to.uuid) {
      throw Exception("No puedes transferirte a ti mismo");
    }

    if (amount <= 0) {
      throw Exception("El monto debe ser mayor a 0");
    }

    if (from.balance < amount) {
      throw Exception("Fondos insuficientes");
    }

    // 🧾 CREAR TRANSACCIÓN
    final tx = Transaction()
      ..idTx = const Uuid().v4()
      ..fromUser = from.uuid
      ..toUser = to.uuid
      ..amount = amount
      ..timestamp = DateTime.now();

    // 💾 GUARDAR EN BASE DE DATOS
    await IsarService.isar.writeTxn(() async {
      from.balance -= amount;
      to.balance += amount;

      await IsarService.isar.users.putAll([from, to]);
      await IsarService.isar.transactions.put(tx);
    });

    // 🔗 AGREGAR A BLOCKCHAIN (FUERA DE LA TX)
    await BlockchainService.addBlock([tx]);
  }
}