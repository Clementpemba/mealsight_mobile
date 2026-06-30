import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart';
import '../models/child_model.dart';
import '../models/meal_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('mealsight.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getApplicationDocumentsDirectory();
    final path = join(dbPath.path, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE children (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        dob TEXT NOT NULL,
        gender TEXT NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE meals (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        childId INTEGER NOT NULL,
        date TEXT NOT NULL,
        foods TEXT NOT NULL,
        calories INTEGER NOT NULL,
        protein REAL NOT NULL,
        carbs REAL NOT NULL,
        fat REAL NOT NULL,
        fiber REAL NOT NULL,
        score INTEGER NOT NULL,
        FOREIGN KEY (childId) REFERENCES children (id) ON DELETE CASCADE
      )
    ''');
  }

  // Child CRUD
  Future<int> insertChild(Child child) async {
    final db = await database;
    return await db.insert('children', child.toMap());
  }

  Future<List<Child>> getAllChildren() async {
    final db = await database;
    final result = await db.query('children', orderBy: 'name ASC');
    return result.map((json) => Child.fromMap(json)).toList();
  }

  Future<int> deleteChild(int id) async {
    final db = await database;
    await db.delete('meals', where: 'childId = ?', whereArgs: [id]);
    return await db.delete('children', where: 'id = ?', whereArgs: [id]);
  }

  // Meal CRUD
  Future<int> insertMeal(Meal meal) async {
    final db = await database;
    return await db.insert('meals', meal.toMap());
  }

  Future<List<Meal>> getMealsByChild(int childId) async {
    final db = await database;
    final result = await db.query(
      'meals',
      where: 'childId = ?',
      whereArgs: [childId],
      orderBy: 'date DESC',
    );
    return result.map((json) => Meal.fromMap(json)).toList();
  }

  Future<List<Meal>> getAllMeals() async {
    final db = await database;
    final result = await db.query('meals', orderBy: 'date DESC');
    return result.map((json) => Meal.fromMap(json)).toList();
  }

  Future<int> deleteMeal(int id) async {
    final db = await database;
    return await db.delete('meals', where: 'id = ?', whereArgs: [id]);
  }
}