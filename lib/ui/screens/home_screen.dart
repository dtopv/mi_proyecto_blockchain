import 'package:flutter/material.dart';
import 'package:isar/isar.dart';

import '../../services/auth_service.dart';
import '../../services/blockchain_service.dart';
import '../../services/nearby_service.dart';
import '../../data/datasources/local/isar_service.dart';
import '../../data/models/user.dart';
import '../../data/models/block.dart';
import '../widgets/action_button.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final NearbyService _nearbyService = NearbyService();
  double totalBalance = 0;
  bool blockchainValid = true;
  User? currentUser;

  @override
  void initState() {
    super.initState();
    loadData();
    _startNearbyNetwork();
  }

  void _startNearbyNetwork() async {
    bool ok = await _nearbyService.checkPermissions();
    if (ok) {
      await _nearbyService.startNetwork();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    loadData();
  }

  Future<void> loadData() async {
    final user = AuthService.currentUser;
    if (user == null) return;

    final blocks = await IsarService.isar.blocks.where().findAll();
    final valid = BlockchainService.validateChain(blocks);

    setState(() {
      currentUser = user;
      totalBalance = user.balance;
      blockchainValid = valid;
    });
  }

  void logout() {
    _nearbyService.stopAll();
    AuthService.logout();
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF19B7C1);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: primaryColor,
        elevation: 0,
        title: const Text(
          "MENU PRINCIPAL",
          style: TextStyle(fontWeight: FontWeight.w300, letterSpacing: 2),
        ),
        centerTitle: true,
        actions: [
          ValueListenableBuilder<Map<String, User>>(
            valueListenable: _nearbyService.connectedPeers,
            builder: (context, peers, _) {
              return Padding(
                padding: const EdgeInsets.all(8.0),
                child: Center(
                  child: Badge(
                    label: Text(peers.length.toString()),
                    backgroundColor: peers.isNotEmpty ? Colors.green : Colors.black45,
                    child: const Icon(Icons.people_outline),
                  ),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout_outlined),
            onPressed: logout,
          )
        ],
      ),
      body: currentUser == null
          ? const Center(child: CircularProgressIndicator(color: primaryColor))
          : RefreshIndicator(
              onRefresh: loadData,
              color: primaryColor,
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
                children: [
                  // User Header
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 30,
                        backgroundColor: primaryColor,
                        child: Icon(Icons.person, color: Colors.white, size: 35),
                      ),
                      const SizedBox(width: 15),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            currentUser!.username.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                          const Text("Sesión Activa", style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  // Balance Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      color: primaryColor,
                      borderRadius: BorderRadius.circular(0),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "BALANCE TOTAL",
                          style: TextStyle(color: Colors.white70, letterSpacing: 1),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          "\$ ${totalBalance.toStringAsFixed(2)}",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 35,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Action Buttons
                  ActionButton(
                    text: "Transferir activos",
                    onTap: () => Navigator.pushNamed(context, '/transfer'),
                  ),
                  ActionButton(
                    text: "Red y usuarios",
                    onTap: () => Navigator.pushNamed(context, '/bluetooth'),
                  ),
                  ActionButton(
                    text: "Mercado de préstamos",
                    onTap: () => Navigator.pushNamed(context, '/loans'),
                  ),
                  ActionButton(
                    text: "Ver blockchain",
                    onTap: () => Navigator.pushNamed(context, '/blockchain'),
                  ),

                  const SizedBox(height: 30),

                  // Status
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          blockchainValid ? Icons.verified_user : Icons.gpp_bad,
                          color: blockchainValid ? primaryColor : Colors.red,
                        ),
                        const SizedBox(width: 15),
                        Text(
                          blockchainValid ? "BLOCKCHAIN VERIFIED" : "INTEGRITY COMPROMISED",
                          style: TextStyle(
                            color: blockchainValid ? primaryColor : Colors.red,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
