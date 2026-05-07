import 'package:isar/isar.dart';
import 'package:uuid/uuid.dart';
import '../data/datasources/local/isar_service.dart';
import '../data/models/user.dart';

class AuthService {
  // 👤 Usuario en sesión
  static User? currentUser;

  // 🔍 Getter para compatibilidad con HomeScreen
  static User? get user => currentUser;

  // 📝 REGISTRO
  static Future<void> register({
    required String username,
    required String password,
  }) async {
    final existing = await IsarService.isar.users
        .filter()
        .usernameEqualTo(username)
        .findFirst();

    if (existing != null) {
      throw Exception("El usuario ya existe");
    }

    final newUser = User()
      ..uuid = const Uuid().v4()
      ..name = username
      ..username = username
      ..password = password
      ..balance = 100.0; // Saldo inicial

    await IsarService.isar.writeTxn(() async {
      await IsarService.isar.users.put(newUser);
    });

    currentUser = newUser;
  }

  // 🔐 LOGIN
  static Future<User> login({
    required String username,
    required String password,
  }) async {
    final userResult = await IsarService.isar.users
        .filter()
        .usernameEqualTo(username)
        .and()
        .passwordEqualTo(password)
        .findFirst();

    if (userResult == null) {
      throw Exception("Credenciales incorrectas");
    }

    currentUser = userResult;
    return userResult;
  }

  // 🚪 LOGOUT
  static void logout() {
    currentUser = null;
  }
}
