import 'package:flutter/material.dart';
import '../../data/models/user.dart';
import '../../services/transaction_service.dart';
import '../../services/nearby_service.dart';
import '../../services/auth_service.dart';

class TransferScreen extends StatefulWidget {
  const TransferScreen({super.key});

  @override
  State<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends State<TransferScreen> {
  final NearbyService _nearbyService = NearbyService();
  final primaryColor = const Color(0xFF19B7C1);

  User? fromUser = AuthService.currentUser;
  User? toUser;
  final amountController = TextEditingController();

  // Es importante liberar el controlador para evitar fugas de memoria
  @override
  void dispose() {
    amountController.dispose();
    super.dispose();
  }

  Future<void> makeTransfer() async {
    if (fromUser == null || toUser == null) return;

    final amount = double.tryParse(amountController.text) ?? 0;

    // Validación básica de monto
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Por favor, ingrese un monto válido")),
      );
      return;
    }

    try {
      await TransactionService.transfer(
        from: fromUser!,
        to: toUser!,
        amount: amount,
      );

      // Sincronización con peers cercanos
      await _nearbyService.broadcastData(
          await _nearbyService.exportBlockchainForBroadcast()
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Transferencia completada y sincronizada")),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: primaryColor,
        elevation: 0,
        title: const Text(
            "TRANSACCIONES",
            style: TextStyle(fontWeight: FontWeight.w300, letterSpacing: 1.5)
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Header Info
          Container(
            width: double.infinity,
            color: primaryColor,
            padding: const EdgeInsets.only(bottom: 30, left: 30, right: 30),
            child: Column(
              children: [
                const Icon(Icons.send_outlined, color: Colors.white, size: 50),
                const SizedBox(height: 10),
                Text(
                  "DE: ${fromUser?.username.toUpperCase() ?? 'NONE'}",
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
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
                  const Text(
                      "SELECCIONE UNA CUENTA CERCANA:",
                      style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)
                  ),
                  const SizedBox(height: 10),

                  // Peer List
                  Expanded(
                    child: ValueListenableBuilder<Map<String, User>>(
                      valueListenable: _nearbyService.connectedPeers,
                      builder: (context, peers, _) {
                        if (peers.isEmpty) {
                          return Center(
                            child: Text(
                              "NO SE ENCONTRARON CUENTAS\nAsegúrese de que la red esté activa",
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                            ),
                          );
                        }

                        return ListView.builder(
                          itemCount: peers.length,
                          itemBuilder: (context, index) {
                            final user = peers.values.elementAt(index);
                            bool isSelected = toUser?.uuid == user.uuid;

                            return GestureDetector(
                              onTap: () => setState(() => toUser = user),
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(15),
                                decoration: BoxDecoration(
                                  color: isSelected ? primaryColor.withOpacity(0.1) : Colors.grey.shade50,
                                  border: Border.all(
                                      color: isSelected ? primaryColor : Colors.grey.shade200
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                        Icons.person_outline,
                                        color: isSelected ? primaryColor : Colors.grey
                                    ),
                                    const SizedBox(width: 15),
                                    Text(
                                        user.name.toUpperCase(),
                                        style: TextStyle(
                                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal
                                        )
                                    ),
                                    const Spacer(),
                                    if (isSelected)
                                      Icon(Icons.check_circle, color: primaryColor, size: 20),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Amount Field
                  Container(
                    color: Colors.grey.shade100,
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: TextField(
                      controller: amountController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        hintText: "CANTIDAD A ENVIAR (\$)",
                        border: InputBorder.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Action Button
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: toUser == null ? null : makeTransfer,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: Colors.grey.shade300,
                        // SOLUCIÓN AL ERROR: Eliminado el 'const' de aquí
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.zero,
                        ),
                      ),
                      child: const Text(
                          "CONFIRMAR TRANSFERENCIA",
                          style: TextStyle(fontWeight: FontWeight.bold)
                      ),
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
