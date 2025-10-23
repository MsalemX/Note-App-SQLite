// ignore_for_file: depend_on_referenced_packages

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class SqliteDatabase {
  static Database? _db;

  // التحقق من وجود قاعدة البيانات أو إنشاؤها
  Future<Database> get db async {
    if (_db != null) {
      return _db!;
    } else {
      _db = await _initialDb();
      return _db!;
    }
  }

  // تهيئة قاعدة البيانات
  Future<Database> _initialDb() async {
    String databasePath = await getDatabasesPath();
    String path = join(databasePath, 'note_app_database.db');

    Database database = await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );

    return database;
  }

  // إنشاء جدول الملاحظات
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE notes(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT,
        content TEXT,
        date TEXT
      )
    ''');
  }

  //إضافة ملاحظة جديدة
  Future<int> insertNote(Map<String, dynamic> note) async {
    Database myDb = await db;
    return await myDb.insert('notes', note);
  }

  //جلب كل الملاحظات
  Future<List<Map<String, dynamic>>> getAllNotes() async {
    Database myDb = await db;
    return await myDb.query('notes', orderBy: 'id DESC');
  }

  //التعديل
  Future<int> updateNote(int id, Map<String, dynamic> note) async {
    Database myDb = await db;
    return await myDb.update('notes', note, where: 'id = ?', whereArgs: [id]);
  }

  //الحدف
  Future<int> deleteNote(int id) async {
    Database myDb = await db;
    return await myDb.delete('notes', where: 'id = ?', whereArgs: [id]);
  }
}
