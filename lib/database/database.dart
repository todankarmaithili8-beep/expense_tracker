import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '/models/expense.dart';

class DatabaseHelper {
  DatabaseHelper._privateConstructor();

  static final DatabaseHelper instance =
  DatabaseHelper._privateConstructor();

  static Database? _database;

  // Open Database
  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDatabase();
    return _database!;
  }

  // Create Database
  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), "expenses.db");

    print("Database Path : $path");

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE expenses(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            amount REAL NOT NULL,
            category TEXT NOT NULL,
            date TEXT NOT NULL,
            notes TEXT
          )
        ''');
      },
    );
  }

  // Insert Expense
  Future<int> insertExpense(Expense expense) async {
    final db = await database;

    int id = await db.insert(
      "expenses",
      expense.toMap(),
    );

    print("Inserted Expense ID : $id");

    final result = await db.query("expenses");
    print("Database Data : $result");

    return id;
  }

  // Get All Expenses
  Future<List<Expense>> getExpenses() async {
    final db = await database;

    final maps = await db.query(
      "expenses",
      orderBy: "id DESC",
    );

    print("Expenses : $maps");

    return maps.map((e) => Expense.fromMap(e)).toList();
  }

  // Get Expense By ID
  Future<Expense?> getExpenseById(int id) async {
    final db = await database;

    final maps = await db.query(
      "expenses",
      where: "id = ?",
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Expense.fromMap(maps.first);
    }

    return null;
  }

  // Update Expense
  Future<int> updateExpense(Expense expense) async {
    final db = await database;

    return await db.update(
      "expenses",
      expense.toMap(),
      where: "id = ?",
      whereArgs: [expense.id],
    );
  }

  // Delete Single Expense
  Future<int> deleteExpense(int id) async {
    final db = await database;

    return await db.delete(
      "expenses",
      where: "id = ?",
      whereArgs: [id],
    );
  }

  // Delete All Expenses
  Future<int> deleteAllExpenses() async {
    final db = await database;

    return await db.delete("expenses");
  }
}