import 'package:flutter/material.dart';
import '../../services/nearby_service.dart';
import '../../data/models/user.dart';

class BluetoothScreen extends StatefulWidget {
  const BluetoothScreen({super.key});

  @override
  State<BluetoothScreen> createState() => _BluetoothScreenState();
}

class _BluetoothScreenState extends State<BluetoothScreen> {
  final NearbyService _nearbyService = NearbyService();
  final primaryColor = const Color(0xFF19B7C1);
  bool isRunning = false;

  void toggleNetwork() async {
    if (isRunning) {
      await _nearbyService.stopAll();
      setState(() => isRunning = false);
    } else {
      bool ok = await _nearbyService.checkPermissions();
      if (!ok) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Permisos denegados")),
          );
        }
        return;
      }
      await _nearbyService.startNetwork();
      setState(() => isRunning = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: primaryColor,
        elevation: 0,
        title: const Text("RED Y USUARIOS", style: TextStyle(fontWeight: FontWeight.w300, letterSpacing: 1.5)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Status Header
          Container(
            width: double.infinity,
            color: primaryColor,
            padding: const EdgeInsets.only(bottom: 30, left: 30, right: 30),
            child: Column(
              children: [
                Icon(isRunning ? Icons.wifi_tethering : Icons.portable_wifi_off, color: Colors.white, size: 50),
                const SizedBox(height: 10),
                Text(
                  isRunning ? "RED ACTIVA" : "RED DESCONECTADA",
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: 200,
                  height: 45,
                  child: ElevatedButton(
                    onPressed: toggleNetwork,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isRunning ? Colors.red.shade700 : Colors.black,
                      foregroundColor: Colors.white,
                      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                    ),
                    child: Text(isRunning ? "DETENER RED" : "INICIAR RED"),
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
                  const Text("USUARIOS CONECTADOS:", style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),

                  Expanded(
                    child: ValueListenableBuilder<Map<String, User>>(
                      valueListenable: _nearbyService.connectedPeers,
                      builder: (context, peers, _) {
                        if (peers.isEmpty) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.radar, size: 40, color: Colors.grey.shade200),
                                const SizedBox(height: 10),
                                Text(
                                  isRunning ? "ESCANEO DE USUARIOS..." : "INICIAR RED PARA ESCANEAR",
                                  style: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                                ),
                              ],
                            ),
                          );
                        }

                        return ListView.builder(
                          itemCount: peers.length,
                          itemBuilder: (context, index) {
                            final user = peers.values.elementAt(index);
                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey.shade200),
                              ),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: primaryColor.withOpacity(0.1),
                                    child: const Icon(Icons.person, color: Color(0xFF19B7C1)),
                                  ),
                                  const SizedBox(width: 15),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(user.name.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold)),
                                      Text("BALANCE: \$${user.balance.toStringAsFixed(2)}", style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                    ],
                                  ),
                                  const Spacer(),
                                  const Icon(Icons.link, color: Colors.green),
                                ],
                              ),
                            );
                          },
                        );
                      },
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
