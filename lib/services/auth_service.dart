import 'package:isar/isar.dart';
import 'package:uuid/uuid.dart';
import '../data/datasources/local/isar_service.dart';
import '../data/models/user.dart';

class AuthService {
  static String? _currentUserUuid;

  static User? get currentUser {
    if (_currentUserUuid == null) return null;
    // Buscamos al usuario en la DB para tener siempre el balance más fresco
    return IsarService.isar.users.filter().uuidEqualTo(_currentUserUuid!).findFirstSync();
  }

  // Atajo para el HomeScreen
  static User? get user => currentUser;

  // Stream para que la UI sepa cuando el balance de este usuario cambia
  static Stream<void> get currentUserStream {
    return IsarService.isar.users.watchLazy();
  }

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
      ..balance = 100.0;

    await IsarService.isar.writeTxn(() async {
      await IsarService.isar.users.put(newUser);
    });

    _currentUserUuid = newUser.uuid;
  }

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

    _currentUserUuid = userResult.uuid;
    return userResult;
  }

  static void logout() {
    _currentUserUuid = null;
  }
}
