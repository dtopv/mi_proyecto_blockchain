import 'dart:convert';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'sync_service.dart';

class BluetoothService {
  List<ScanResult> devices = [];

  // 🔍 ESCANEAR
  Future<void> startScan(Function(List<ScanResult>) onUpdate) async {
    devices.clear();

    await FlutterBluePlus.startScan(
      timeout: const Duration(seconds: 5),
    );

    FlutterBluePlus.onScanResults.listen((results) {
      devices = results;
      onUpdate(devices);
    });
  }

  // 🔵 MÉTODO PRINCIPAL: SINCRONIZAR
  Future<void> syncDevice(ScanResult result) async {
    final device = result.device;

    print("Conectando a ${device.name}...");

    await device.connect();

    final services = await device.discoverServices();

    for (var service in services) {
      for (var characteristic in service.characteristics) {

        if (characteristic.properties.write &&
            characteristic.properties.notify) {

          print("Característica válida encontrada");

          // 📥 ESCUCHAR DATOS (Con Buffer)
          await characteristic.setNotifyValue(true);
          String buffer = "";

          characteristic.lastValueStream.listen((value) async {
            String part = utf8.decode(value);
            
            if (part.contains("END_SIGNAL")) {
              buffer += part.replaceAll("END_SIGNAL", "");
              try {
                final jsonData = jsonDecode(buffer);
                await SyncService.importData(jsonData);
                print("Sincronización completa");
              } catch (e) {
                print("Error al decodificar: $e");
              }
              buffer = ""; // Limpiar para la próxima
            } else {
              buffer += part;
            }
          });

          // 📤 ENVIAR DATOS
          final data = await SyncService.exportData();
          final jsonString = jsonEncode(data) + "END_SIGNAL"; // Añadimos señal de fin

          await _sendInChunks(characteristic, jsonString);

          print("Datos enviados correctamente");

          return;
        }
      }
    }

    print("No se encontró característica válida");
  }

  // 📦 ENVÍO POR CHUNKS (BLE limitación)
  Future<void> _sendInChunks(
      BluetoothCharacteristic characteristic,
      String data,
      ) async {
    const chunkSize = 20;

    for (int i = 0; i < data.length; i += chunkSize) {
      final chunk = data.substring(
        i,
        i + chunkSize > data.length ? data.length : i + chunkSize,
      );

      await characteristic.write(
        utf8.encode(chunk),
        withoutResponse: false,
      );

      await Future.delayed(const Duration(milliseconds: 50));
    }
  }
}