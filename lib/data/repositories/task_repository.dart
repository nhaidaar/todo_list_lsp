import '../../core/database/database_helper.dart';
import '../models/task.dart';

class TaskRepository {
  final DatabaseHelper databaseHelper = DatabaseHelper.instance;

  Future<List<Task>> getAllTasks() async {
    final db = await databaseHelper.database;
    final result = await db.query('tasks', orderBy: 'due_date ASC');
    return result.map((map) => Task.fromMap(map)).toList();
  }

  Future<List<Task>> getTasksByPriority(bool priority) async {
    final db = await databaseHelper.database;
    final result = await db.query(
      'tasks',
      where: 'priority = ?',
      whereArgs: [priority ? 1 : 0],
      orderBy: 'due_date ASC',
    );
    return result.map((map) => Task.fromMap(map)).toList();
  }

  Future<Task?> getTaskById(int id) async {
    final db = await databaseHelper.database;
    final result = await db.query('tasks', where: 'id = ?', whereArgs: [id]);

    if (result.isNotEmpty) {
      return Task.fromMap(result.first);
    }
    return null;
  }

  Future<int> createTask(Task task) async {
    final db = await databaseHelper.database;
    final map = task.toMap();
    map.remove('id');
    return await db.insert('tasks', map);
  }

  Future<int> updateTask(Task task) async {
    final db = await databaseHelper.database;
    return await db.update('tasks', task.toMap(), where: 'id = ?', whereArgs: [task.id]);
  }

  Future<int> deleteTask(int id) async {
    final db = await databaseHelper.database;
    return await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> toggleTaskCompletion(int id, bool isCompleted) async {
    final db = await databaseHelper.database;
    return await db.update(
      'tasks',
      {'is_completed': isCompleted ? 1 : 0, 'updated_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> getCompletedTasksCount() async {
    final db = await databaseHelper.database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM tasks WHERE is_completed = 1');
    return result.first['count'] as int;
  }

  Future<int> getPendingTasksCount() async {
    final db = await databaseHelper.database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM tasks WHERE is_completed = 0');
    return result.first['count'] as int;
  }

  Future<Map<int, int>> getWeeklyCompletedTasks() async {
    final db = await databaseHelper.database;
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));

    final result = await db.rawQuery(
      '''
      SELECT strftime('%w', updated_at) as day_of_week, COUNT(*) as count
      FROM tasks
      WHERE is_completed = 1
        AND date(updated_at) >= date(?)
        AND date(updated_at) <= date(?)
      GROUP BY strftime('%w', updated_at)
    ''',
      [startOfWeek.toIso8601String().split('T')[0], now.toIso8601String().split('T')[0]],
    );

    final Map<int, int> weeklyData = {};
    for (int i = 0; i < 7; i++) {
      weeklyData[i] = 0;
    }

    for (final row in result) {
      final dayOfWeek = int.parse(row['day_of_week'] as String);
      weeklyData[dayOfWeek] = row['count'] as int;
    }

    return weeklyData;
  }
}
