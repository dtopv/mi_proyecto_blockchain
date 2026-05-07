import 'package:flutter/material.dart';
import 'data/datasources/local/isar_service.dart';

import 'presentation/screens/login_screen.dart';
import 'presentation/screens/register_screen.dart';
import 'presentation/screens/transfer_screen.dart';
import 'presentation/screens/blockchain_screen.dart';
import 'presentation/screens/bluetooth_screen.dart';
import 'presentation/screens/loan_list_screen.dart';
import 'ui/screens/home_screen.dart';

import 'services/blockchain_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await IsarService.init();
  await BlockchainService.ensureGenesisBlock();

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      // 👇 ahora SIEMPRE inicia en login
      initialRoute: '/login',

      routes: {
        '/login': (context) => LoginScreen(),
        '/home': (context) => HomeScreen(),
        '/register': (context) => RegisterScreen(),
        '/transfer': (context) => TransferScreen(),
        '/bluetooth': (context) => const BluetoothScreen(),
        '/loans': (context) => LoanListScreen(),
        '/blockchain': (context) => BlockchainScreen(),
      },
    );
  }
}
