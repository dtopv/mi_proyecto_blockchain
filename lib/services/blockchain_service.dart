import 'dart:convert';
import 'package:crypto/crypto.dart';
import '../data/datasources/local/isar_service.dart';
import '../data/models/block.dart';
import '../data/models/transaction.dart';
import 'package:isar/isar.dart';

class BlockchainService {
  static String generateHash(String input) {
    return sha256.convert(utf8.encode(input)).toString();
  }

  static Future<Block?> getLastBlock() async {
    final blocks = await IsarService.isar.blocks.where().findAll();

    if (blocks.isEmpty) return null;

    blocks.sort((a, b) => b.index.compareTo(a.index));
    return blocks.first;
  }

  static Future<void> addBlock(List<Transaction> transactions) async {
    // Asegurarse de que el bloque génesis existe antes de añadir nuevos
    await ensureGenesisBlock();

    final lastBlock = await getLastBlock();

    final index = lastBlock == null ? 0 : lastBlock.index + 1;
    final previousHash = lastBlock?.hash ?? "GENESIS";

    final data = jsonEncode(
      transactions.map((e) => e.idTx).toList(),
    );

    final hash = generateHash("$index$previousHash$data");

    final block = Block()
      ..index = index
      ..previousHash = previousHash
      ..hash = hash
      ..data = data
      ..timestamp = DateTime.now();

    await IsarService.isar.writeTxn(() async {
      await IsarService.isar.blocks.put(block);
    });
  }

  static Future<void> ensureGenesisBlock() async {
    final blocks = await IsarService.isar.blocks.where().findAll();
    if (blocks.isEmpty) {
      final genesis = Block()
        ..index = 0
        ..previousHash = "0"
        ..data = "Genesis Block"
        ..timestamp = DateTime.now();
      
      genesis.hash = generateHash("${genesis.index}${genesis.previousHash}${genesis.data}");

      await IsarService.isar.writeTxn(() async {
        await IsarService.isar.blocks.put(genesis);
      });
    }
  }

  static bool validateChain(List<Block> blocks) {
    if (blocks.isEmpty) return true;

    // Ordenar por índice
    blocks.sort((a, b) => a.index.compareTo(b.index));

    for (int i = 1; i < blocks.length; i++) {
      final current = blocks[i];
      final previous = blocks[i - 1];

      // 🔗 Validar enlace
      if (current.previousHash != previous.hash) {
        print("Error: hash anterior inválido");
        return false;
      }

      // 🔐 Validar hash
      final recalculated = generateHash(
        "${current.index}${current.previousHash}${current.data}",
      );

      if (current.hash != recalculated) {
        print("Error: hash corrupto");
        return false;
      }
    }

    return true;
  }
}