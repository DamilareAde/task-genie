import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/task.dart';
import '../models/category.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('tasks_final.db'); // New DB name forces recreation
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    const idType = 'TEXT PRIMARY KEY';
    const textType = 'TEXT NOT NULL';
    const intType = 'INTEGER NOT NULL';

    await db.execute('''
    CREATE TABLE $tableCategories (
      ${CategoryFields.id} INTEGER PRIMARY KEY AUTOINCREMENT,
      ${CategoryFields.name} TEXT NOT NULL UNIQUE
    )
    ''');

    await db.execute('''
    CREATE TABLE $tableTasks (
      ${TaskFields.id} $idType,
      ${TaskFields.title} $textType,
      ${TaskFields.description} TEXT,
      ${TaskFields.dueDate} $textType,
      ${TaskFields.priority} $intType,
      ${TaskFields.isCompleted} $intType,
      ${TaskFields.categoryId} INTEGER,
      ${TaskFields.reminderEnabled} $intType,
      FOREIGN KEY (${TaskFields.categoryId}) REFERENCES $tableCategories (${CategoryFields.id}) ON DELETE SET NULL
    )
    ''');

    await db.insert(tableCategories, {'name': 'General'});
  }

  // --- Category Methods ---
  Future<Category> createCategory(Category category) async {
    final db = await instance.database;
    final id = await db.insert(tableCategories, category.toMap());
    return category.copyWith(id: id);
  }

  Future<List<Category>> readAllCategories() async {
    final db = await instance.database;
    final result = await db.query(tableCategories, orderBy: '${CategoryFields.name} ASC');
    return result.map((json) => Category.fromMap(json)).toList();
  }

  Future<int> updateCategory(Category category) async {
    final db = await instance.database;
    return db.update(tableCategories, category.toMap(), where: '${CategoryFields.id} = ?', whereArgs: [category.id]);
  }

  Future<int> deleteCategory(int id) async {
    final db = await instance.database;
    return await db.delete(tableCategories, where: '${CategoryFields.id} = ?', whereArgs: [id]);
  }

  // --- Task Methods ---
  Future<Task> createTask(Task task) async {
    final db = await instance.database;
    await db.insert(tableTasks, task.toMap());
    return task;
  }

  Future<List<Task>> readAllTasks() async {
    final db = await instance.database;
    final result = await db.query(tableTasks, orderBy: '${TaskFields.dueDate} ASC');
    return result.map((json) => Task.fromMap(json)).toList();
  }

  Future<int> updateTask(Task task) async {
    final db = await instance.database;
    return db.update(tableTasks, task.toMap(), where: '${TaskFields.id} = ?', whereArgs: [task.id]);
  }

  Future<int> deleteTask(String id) async {
    final db = await instance.database;
    return await db.delete(tableTasks, where: '${TaskFields.id} = ?', whereArgs: [id]);
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}