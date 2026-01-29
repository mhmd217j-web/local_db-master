import 'package:local_db/models/tasks.dart';
import 'package:local_db/models/categories.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class Dbhelber {
  static Database? _db;

  Future<Database?> get localDb async {
    if (_db != null) return _db;
    _db = await initData();
    return _db;
  }

  Future<Database> initData() async {
    var path = join(await getDatabasesPath(), 'tasks.db');
    Database localDB = await openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
    );
    return localDB;
  }

  _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE Categories(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE
      )
    ''');

    await db.execute('''
      CREATE TABLE tasks(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT,
        category_id INTEGER,
        is_completed INTEGER DEFAULT 0,
        FOREIGN KEY (category_id) REFERENCES Categories(id)
      )
    ''');

    await db.insert('Categories', {'name': 'دراسة'});
    await db.insert('Categories', {'name': 'عمل'});
  }

  Future<List<Map>> selectData(String sql) async {
    Database? db = await localDb;
    List<Map> response = await db!.rawQuery(sql);
    return response;
  }

  Future<List<Task>> getTasks() async {
    Database? db = await localDb;
    final List<Map<String, dynamic>> response = await db!.rawQuery('''
      SELECT t.*, c.name as category_name 
      FROM tasks t 
      LEFT JOIN Categories c ON t.category_id = c.id
    ''');
    return response.map((e) => Task.fromMap(e)).toList();
  }

  Future<List<Category>> getCategoriesWithTaskCount() async {
    Database? db = await localDb;
    final List<Map<String, dynamic>> response = await db!.rawQuery('''
      SELECT c.*, COUNT(t.id) as task_count 
      FROM Categories c 
      LEFT JOIN tasks t ON c.id = t.category_id 
      GROUP BY c.id
    ''');
    return response.map((e) => Category.fromMap(e)).toList();
  }

  Future<int> insertTask(
    String title,
    String description,
    int categoryId,
  ) async {
    Database? db = await localDb;
    int response = await db!.insert('tasks', {
      'title': title,
      'description': description,
      'category_id': categoryId,
      'is_completed': 0,
    });
    return response;
  }

  Future<int> insertCategory(String name) async {
    Database? db = await localDb;
    int response = await db!.insert('Categories', {'name': name});
    return response;
  }

  Future<int> updateTask(
    int id,
    String title,
    String description,
    int categoryId,
    bool isCompleted,
  ) async {
    Database? db = await localDb;
    int response = await db!.update(
      'tasks',
      {
        'title': title,
        'description': description,
        'category_id': categoryId,
        'is_completed': isCompleted ? 1 : 0,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
    return response;
  }

  Future<int> toggleTaskCompletion(int id, bool isCompleted) async {
    Database? db = await localDb;
    int response = await db!.update(
      'tasks',
      {'is_completed': isCompleted ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
    return response;
  }

  Future<int> updateData(String sql) async {
    Database? db = await localDb;
    int response = await db!.rawUpdate(sql);
    return response;
  }

  Future<int> deleteData(String sql) async {
    Database? db = await localDb;
    int response = await db!.rawDelete(sql);
    return response;
  }

  Future<int> deleteTask(int id) async {
    Database? db = await localDb;
    int response = await db!.delete('tasks', where: 'id = ?', whereArgs: [id]);
    return response;
  }

  Future<int> deleteCategory(int id) async {
    Database? db = await localDb;
    int response = await db!.delete(
      'Categories',
      where: 'id = ?',
      whereArgs: [id],
    );
    return response;
  }
}
