import '../../core/database/database_helper.dart';
import '../models/user.dart';

class UserRepository {
  final DatabaseHelper databaseHelper = DatabaseHelper.instance;

  Future<User?> login(String username, String password) async {
    final db = await databaseHelper.database;
    final result = await db.query('users', where: 'username = ? AND password = ?', whereArgs: [username, password]);

    if (result.isNotEmpty) {
      return User.fromMap(result.first);
    }
    return null;
  }

  Future<User?> getUserByUsername(String username) async {
    final db = await databaseHelper.database;
    final result = await db.query('users', where: 'username = ?', whereArgs: [username]);

    if (result.isNotEmpty) {
      return User.fromMap(result.first);
    }
    return null;
  }

  Future<bool> updatePassword(int userId, String currentPassword, String newPassword) async {
    final db = await databaseHelper.database;

    // Verify current password
    final user = await db.query('users', where: 'id = ? AND password = ?', whereArgs: [userId, currentPassword]);

    if (user.isEmpty) {
      return false;
    }

    // Update password
    await db.update('users', {'password': newPassword}, where: 'id = ?', whereArgs: [userId]);

    return true;
  }
}
