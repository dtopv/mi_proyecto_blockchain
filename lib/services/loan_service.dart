import 'package:uuid/uuid.dart';
import '../data/datasources/local/isar_service.dart';
import '../data/models/loan_request.dart';
import '../data/models/user.dart';
import 'transaction_service.dart';

class LoanService {
  static Future<void> requestLoan({
    required User user,
    required double amount,
  }) async {
    final request = LoanRequest()
      ..idRequest = const Uuid().v4()
      ..userId = user.uuid
      ..amount = amount
      ..approved = false
      ..createdAt = DateTime.now();

    await IsarService.isar.writeTxn(() async {
      await IsarService.isar.loanRequests.put(request);
    });
  }

  static Future<void> approveLoan({
    required LoanRequest request,
    required User lender,
    required User borrower,
  }) async {
    // 🏦 La aprobación de un préstamo es una transferencia de dinero
    // de quien presta (lender) hacia quien lo solicitó (borrower).
    
    await TransactionService.transfer(
      from: lender,    // Descuenta de aquí
      to: borrower,    // Suma aquí
      amount: request.amount,
    );

    // Actualizamos el estado del préstamo en la base de datos
    await IsarService.isar.writeTxn(() async {
      request.approved = true;
      await IsarService.isar.loanRequests.put(request);
    });
  }
}
