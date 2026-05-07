import 'package:flutter/material.dart';
import 'package:isar/isar.dart';
import '../../data/datasources/local/isar_service.dart';
import '../../services/loan_service.dart';
import '../../data/models/user.dart';


class LoanRequestScreen extends StatefulWidget {
  const LoanRequestScreen({super.key});

  @override
  State<LoanRequestScreen> createState() => _LoanRequestScreenState();
}

class _LoanRequestScreenState extends State<LoanRequestScreen> {

  final amountCtrl = TextEditingController();

  void requestLoan() async {
    try {
      final amount = double.parse(amountCtrl.text);

      // Obtenemos el primer usuario como solicitante (para el ejemplo)
      final users = await IsarService.isar.users.where().findAll();
      if (users.isEmpty) throw Exception("No hay usuarios registrados");
      final currentUser = users.first;

      await LoanService.requestLoan(
        user: currentUser,
        amount: amount,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Préstamo solicitado")),
      );

      Navigator.pop(context);

    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Solicitar préstamo")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            TextField(
              controller: amountCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: "Monto"),
            ),

            SizedBox(height: 20),

            ElevatedButton(
              onPressed: requestLoan,
              child: Text("Solicitar"),
            )
          ],
        ),
      ),
    );
  }
}