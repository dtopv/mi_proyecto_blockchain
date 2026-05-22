import 'package:flutter/material.dart';
import '../../data/datasources/local/isar_service.dart';
import '../../data/models/loan_request.dart';
import '../../data/models/user.dart';
import '../../services/loan_service.dart';
import '../../services/auth_service.dart';
import '../../services/nearby_service.dart';
import 'package:isar/isar.dart';

class LoanListScreen extends StatefulWidget {
  const LoanListScreen({super.key});

  @override
  State<LoanListScreen> createState() => _LoanListScreenState();
}

class _LoanListScreenState extends State<LoanListScreen> {
  final NearbyService _nearbyService = NearbyService();
  final primaryColor = const Color(0xFF19B7C1);
  final amountCtrl = TextEditingController();

  // Escuchador en tiempo real para la colección de préstamos
  Stream<void> get _loansStream => IsarService.isar.loanRequests.watchLazy();

  Future<void> requestLoan() async {
    final user = AuthService.user;
    if (user == null) return;
    final amount = double.tryParse(amountCtrl.text);
    if (amount == null || amount <= 0) return;

    try {
      await LoanService.requestLoan(user: user, amount: amount);
      await _nearbyService.broadcastData(await _nearbyService.exportBlockchainForBroadcast());
      amountCtrl.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Request sent to network")));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  Future<void> approveLoan(LoanRequest loan) async {
    final me = AuthService.user;
    if (me == null) return;
    try {
      final borrower = await IsarService.isar.users.filter().uuidEqualTo(loan.userId).findFirst();
      if (borrower == null) throw Exception("Prestataria no encontrado");
      await LoanService.approveLoan(request: loan, lender: me, borrower: borrower);
      await _nearbyService.broadcastData(await _nearbyService.exportBlockchainForBroadcast());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Préstamo aprobado y sincronizado")));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final me = AuthService.user;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: primaryColor,
        elevation: 0,
        title: const Text("MERCADO DE PRESTAMOS", style: TextStyle(fontWeight: FontWeight.w300, letterSpacing: 1.5)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: primaryColor,
            padding: const EdgeInsets.only(bottom: 30, left: 30, right: 30),
            child: Column(
              children: [
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: TextField(
                    controller: amountCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(hintText: "CANTIDAD QUE NECESIAS (\$)", border: InputBorder.none),
                  ),
                ),
                const SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: requestLoan,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                    ),
                    child: const Text("SOLICITAR PRESTAMO"),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("SOLICITUDES ACTIVAS:", style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 15),
                  
                  Expanded(
                    child: StreamBuilder(
                      stream: _loansStream,
                      builder: (context, snapshot) {
                        return FutureBuilder<List<LoanRequest>>(
                          future: IsarService.getAllLoans(),
                          builder: (context, snapshot) {
                            final loans = snapshot.data ?? [];
                            if (loans.isEmpty) return Center(child: Text("NO SE ENCONTRARON SOLICITUDES", style: TextStyle(color: Colors.grey.shade300)));

                            return ListView.builder(
                                itemCount: loans.length,
                                itemBuilder: (context, index) {
                                  final loan = loans[index];
                                  bool isMine = loan.userId == me?.uuid;

                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 15),
                                    decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade200)),
                                    child: ListTile(
                                      contentPadding: const EdgeInsets.all(15),
                                      title: Text("\$${loan.amount.toStringAsFixed(2)}", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                                      subtitle: Text(isMine ? "MI SOLICITUD" : "USUARIOS DE LA RED", style: TextStyle(color: primaryColor, letterSpacing: 1, fontSize: 10)),
                                      trailing: (!loan.approved && !isMine)
                                          ? ElevatedButton(
                                              onPressed: () => approveLoan(loan),
                                              style: ElevatedButton.styleFrom(backgroundColor: Colors.black, foregroundColor: Colors.white, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero)),
                                              child: const Text("PRESTAR"),
                                            )
                                          : Icon(loan.approved ? Icons.verified : Icons.hourglass_empty, color: loan.approved ? Colors.green : Colors.grey),
                                    ),
                                  );
                                },
                              );
                          }
                        );
                      }
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
