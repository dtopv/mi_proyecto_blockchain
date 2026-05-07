import 'package:flutter/material.dart';
import '../../data/datasources/local/isar_service.dart';
import '../../data/models/block.dart';
import 'package:isar/isar.dart';

class BlockchainScreen extends StatelessWidget {
  const BlockchainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF19B7C1);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: primaryColor,
        elevation: 0,
        title: const Text("BLOCKCHAIN", style: TextStyle(fontWeight: FontWeight.w300, letterSpacing: 1.5)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: primaryColor,
            padding: const EdgeInsets.only(bottom: 30),
            child: const Column(
              children: [
                Icon(Icons.hub_outlined, color: Colors.white, size: 50),
                SizedBox(height: 10),
                Text("LIBRO MAYOR DISTRIBUIDO", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1)),
              ],
            ),
          ),
          
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: FutureBuilder<List<Block>>(
                future: IsarService.isar.blocks.where().sortByIndexDesc().findAll(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator(color: primaryColor));
                  }
                  
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return Center(child: Text("NO BLOCKS MINED YET", style: TextStyle(color: Colors.grey.shade300)));
                  }

                  final blocks = snapshot.data!;

                  return ListView.builder(
                    itemCount: blocks.length,
                    itemBuilder: (context, i) {
                      final b = blocks[i];

                      return Container(
                        margin: const EdgeInsets.only(bottom: 20),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              color: Colors.grey.shade50,
                              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                              child: Row(
                                children: [
                                  Text("BLOCK #${b.index}", style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
                                  const Spacer(),
                                  Text(b.timestamp.toString().substring(0, 16), style: const TextStyle(color: Colors.grey, fontSize: 10)),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(15),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildHashRow("HASH", b.hash),
                                  const SizedBox(height: 8),
                                  _buildHashRow("PREV", b.previousHash),
                                  const Divider(height: 30),
                                  const Text("DATA:", style: TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 5),
                                  Text(b.data, style: const TextStyle(fontFamily: 'monospace', fontSize: 12)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHashRow(String label, String hash) {
    return Row(
      children: [
        SizedBox(width: 40, child: Text(label, style: const TextStyle(color: Color(0xFF19B7C1), fontWeight: FontWeight.bold, fontSize: 10))),
        Expanded(
          child: Text(
            hash,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.grey, fontSize: 11, fontFamily: 'monospace'),
          ),
        ),
      ],
    );
  }
}
