import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:nearby_connections/nearby_connections.dart';
import 'package:permission_handler/permission_handler.dart';
import 'sync_service.dart';
import 'auth_service.dart';
import '../data/models/user.dart';

class NearbyService {
  static final NearbyService _instance = NearbyService._internal();
  factory NearbyService() => _instance;
  NearbyService._internal();

  // 🌐 CAMBIO A CLUSTER: Permite redes tipo Malla (Mesh)
  final Strategy strategy = Strategy.P2P_CLUSTER;

  final ValueNotifier<Map<String, User>> connectedPeers = ValueNotifier({});

  Future<bool> checkPermissions() async {
    Map<Permission, PermissionStatus> statuses = await [
      Permission.location,
      Permission.bluetooth,
      Permission.bluetoothScan,
      Permission.bluetoothAdvertise,
      Permission.bluetoothConnect,
      Permission.nearbyWifiDevices,
    ].request();
    return statuses.values.every((status) => status.isGranted);
  }

  Future<void> startNetwork() async {
    String name = AuthService.currentUser?.name ?? "Anon";
    await stopAll();

    // 1. Ser visible
    await Nearby().startAdvertising(
      name, strategy,
      onConnectionInitiated: _onConnectionInitiated,
      onConnectionResult: _onConnectionResult,
      onDisconnected: _onDisconnected,
      serviceId: "com.example.mi_proyecto_blockchain",
    );

    // 2. Buscar otros
    await Nearby().startDiscovery(
      name, strategy,
      onEndpointFound: (id, name, serviceId) {
        Nearby().requestConnection(name, id,
            onConnectionInitiated: _onConnectionInitiated,
            onConnectionResult: _onConnectionResult,
            onDisconnected: _onDisconnected
        );
      },
      onEndpointLost: (id) {
        if (id != null) _onDisconnected(id);
      },
      serviceId: "com.example.mi_proyecto_blockchain",
    );
  }

  void _onConnectionInitiated(String id, ConnectionInfo info) {
    Nearby().acceptConnection(id, onPayLoadRecieved: _onPayloadReceived);
  }

  void _onConnectionResult(String id, Status status) {
    if (status == Status.CONNECTED) {
      _sendIdentity(id);
      sendBlockchainData(id);
    }
  }

  void _onDisconnected(String id) {
    final updatedMap = Map<String, User>.from(connectedPeers.value);
    updatedMap.remove(id);
    connectedPeers.value = updatedMap;
  }

  void _onPayloadReceived(String id, Payload payload) async {
    if (payload.type == PayloadType.BYTES) {
      String str = String.fromCharCodes(payload.bytes!);
      Map<String, dynamic> data = jsonDecode(str);

      if (data["type"] == "IDENTITY") {
        final user = User()
          ..uuid = data["uuid"]
          ..name = data["name"]
          ..balance = (data["balance"] as num).toDouble();

        final updatedMap = Map<String, User>.from(connectedPeers.value);
        updatedMap[id] = user;
        connectedPeers.value = updatedMap;
      } else {
        // 📥 Importar datos localmente
        await SyncService.importData(data);
        
        // 🔄 REENVÍO AUTOMÁTICO (Gossip): 
        // Si recibo datos nuevos, los reenvío a mis otros conocidos para que la red se entere
        if (data["isRelay"] != true) {
           data["isRelay"] = true; // Evitar bucles infinitos
           broadcastData(data, excludeId: id);
        }
      }
    }
  }

  void _sendIdentity(String endpointId) {
    final me = AuthService.currentUser;
    if (me == null) return;

    final data = jsonEncode({
      "type": "IDENTITY",
      "uuid": me.uuid,
      "name": me.name,
      "balance": me.balance,
    });
    Nearby().sendBytesPayload(endpointId, Uint8List.fromList(data.codeUnits));
  }

  Future<void> sendBlockchainData(String endpointId) async {
    final data = await SyncService.exportData();
    Nearby().sendBytesPayload(endpointId, Uint8List.fromList(jsonEncode(data).codeUnits));
  }

  Future<Map<String, dynamic>> exportBlockchainForBroadcast() async {
    return await SyncService.exportData();
  }

  // 📢 Enviar a TODOS con opción de excluir (para el reenvío)
  Future<void> broadcastData(Map<String, dynamic> data, {String? excludeId}) async {
    String jsonString = jsonEncode(data);
    Uint8List bytes = Uint8List.fromList(jsonString.codeUnits);
    
    for (String id in connectedPeers.value.keys) {
      if (id == excludeId) continue; // No se lo devolvemos al que nos lo envió
      
      try {
        await Nearby().sendBytesPayload(id, bytes);
      } catch (e) {
        print("Error reenviando a $id: $e");
      }
    }
  }

  Future<void> stopAll() async {
    await Nearby().stopAdvertising();
    await Nearby().stopDiscovery();
    await Nearby().stopAllEndpoints();
    connectedPeers.value = {};
  }
}
