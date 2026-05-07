import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

import '../../models/user.dart';
import '../../models/transaction.dart';
import '../../models/loan_request.dart';
import '../../models/block.dart';

class IsarService {
  static late Isar isar;

  /// 🚀 Inicializa la base de datos
  static Future<void> init() async {
    if (Isar.instanceNames.isNotEmpty) {
      isar = Isar.getInstance()!;
      return;
    }

    final dir = await getApplicationDocumentsDirectory();

    isar = await Isar.open(
      [
        UserSchema,
        TransactionSchema,
        LoanRequestSchema,
        BlockSchema,
      ],
      directory: dir.path,
      inspector: true,
    );
  }

  /// 🔁 Cierra la base de datos (opcional)
  static Future<void> close() async {
    if (Isar.instanceNames.isNotEmpty) {
      await isar.close();
    }
  }

  /// 🧹 Borra toda la base de datos (solo para testing)
  static Future<void> clearDB() async {
    await isar.writeTxn(() async {
      await isar.clear();
    });
  }

  /// 👤 Obtener usuario actual por ID
  static Future<User?> getUserById(Id id) async {
    return await isar.users.get(id);
  }

  /// 👥 Obtener todos los usuarios
  static Future<List<User>> getAllUsers() async {
    return await isar.users.where().findAll();
  }

  /// 💸 Obtener préstamos por usuario
  static Future<List<LoanRequest>> getLoansByUser(String userId) async {
    return await isar.loanRequests
        .filter()
        .userIdEqualTo(userId)
        .findAll();
  }

  /// 💸 Obtener todos los préstamos
  static Future<List<LoanRequest>> getAllLoans() async {
    return await isar.loanRequests.where().findAll();
  }

  /// 💰 Obtener balance actualizado del usuario
  static Future<double> getUserBalance(Id id) async {
    final user = await isar.users.get(id);
    return user?.balance ?? 0;
  }
}
