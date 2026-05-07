import 'package:isar/isar.dart';
import '../data/datasources/local/isar_service.dart';
import '../data/models/user.dart';
import '../data/models/transaction.dart';
import '../data/models/block.dart';
import '../data/models/loan_request.dart';
import 'blockchain_service.dart';

class SyncService {
  static Future<Map<String, dynamic>> exportData() async {
    final users = await IsarService.isar.users.where().findAll();
    final txs = await IsarService.isar.transactions.where().findAll();
    final blocks = await IsarService.isar.blocks.where().findAll();
    final loans = await IsarService.isar.loanRequests.where().findAll();

    return {
      "users": users.map((e) => {
        "uuid": e.uuid,
        "name": e.name,
        "username": e.username,
        "balance": e.balance,
      }).toList(),
      "transactions": txs.map((e) => {
        "idTx": e.idTx,
        "fromUser": e.fromUser,
        "toUser": e.toUser,
        "amount": e.amount,
        "timestamp": e.timestamp.toIso8601String(),
      }).toList(),
      "blocks": blocks.map((e) => {
        "index": e.index,
        "previousHash": e.previousHash,
        "hash": e.hash,
        "data": e.data,
        "timestamp": e.timestamp.toIso8601String(),
      }).toList(),
      "loanRequests": loans.map((e) => {
        "idRequest": e.idRequest,
        "userId": e.userId,
        "amount": e.amount,
        "approved": e.approved,
        "createdAt": e.createdAt.toIso8601String(),
      }).toList(),
    };
  }

  static Future<void> importData(Map<String, dynamic> data) async {
    try {
      final usersData = data["users"] as List;
      final txs = data["transactions"] as List;
      final blocksData = data["blocks"] as List;
      final loansData = (data["loanRequests"] ?? []) as List;

      final incomingBlocks = parseBlocks(blocksData);
      if (!BlockchainService.validateChain(incomingBlocks)) return;

      final localBlocks = await IsarService.isar.blocks.where().findAll();
      
      // Solo aceptamos datos si la cadena es más larga o igual
      if (incomingBlocks.length < localBlocks.length) return;

      await IsarService.isar.writeTxn(() async {
        // 👤 Sincronizar Usuarios y Balances
        for (var u in usersData) {
          final exists = await IsarService.isar.users.filter().uuidEqualTo(u["uuid"]).findFirst();
          if (exists == null) {
            final newUser = User()
              ..uuid = u["uuid"]
              ..name = u["name"]
              ..username = u["username"] ?? ""
              ..password = "sync_pwd" 
              ..balance = (u["balance"] as num).toDouble();
            await IsarService.isar.users.put(newUser);
          } else {
            // Regla de consenso: si la cadena es más larga, aceptamos el balance remoto
            exists.balance = (u["balance"] as num).toDouble();
            exists.name = u["name"];
            await IsarService.isar.users.put(exists);
          }
        }

        // 💸 Sincronizar Transacciones
        for (var t in txs) {
          final exists = await IsarService.isar.transactions.filter().idTxEqualTo(t["idTx"]).findFirst();
          if (exists == null) {
            final newTx = Transaction()
              ..idTx = t["idTx"]
              ..fromUser = t["fromUser"]
              ..toUser = t["toUser"]
              ..amount = (t["amount"] as num).toDouble()
              ..timestamp = DateTime.parse(t["timestamp"]);
            await IsarService.isar.transactions.put(newTx);
          }
        }

        // 🔗 Sincronizar Bloques
        for (var b in blocksData) {
          final exists = await IsarService.isar.blocks.filter().hashEqualTo(b["hash"]).findFirst();
          if (exists == null) {
            final newBlock = Block()
              ..index = b["index"]
              ..previousHash = b["previousHash"]
              ..hash = b["hash"]
              ..data = b["data"]
              ..timestamp = DateTime.parse(b["timestamp"]);
            await IsarService.isar.blocks.put(newBlock);
          }
        }

        // 📝 Sincronizar Préstamos
        for (var l in loansData) {
          final exists = await IsarService.isar.loanRequests.filter().idRequestEqualTo(l["idRequest"]).findFirst();
          if (exists == null) {
            final newLoan = LoanRequest()
              ..idRequest = l["idRequest"]
              ..userId = l["userId"]
              ..amount = (l["amount"] as num).toDouble()
              ..approved = l["approved"]
              ..createdAt = DateTime.parse(l["createdAt"]);
            await IsarService.isar.loanRequests.put(newLoan);
          } else {
            // Actualizar si ya fue aprobado en la red
            if (l["approved"] == true) {
               exists.approved = true;
               await IsarService.isar.loanRequests.put(exists);
            }
          }
        }
      });
    } catch (e) {
      print("Error en importData: $e");
    }
  }

  static List<Block> parseBlocks(List data) {
    return data.map((b) {
      return Block()
        ..index = b["index"]
        ..previousHash = b["previousHash"]
        ..hash = b["hash"]
        ..data = b["data"]
        ..timestamp = DateTime.parse(b["timestamp"]);
    }).toList();
  }
}
