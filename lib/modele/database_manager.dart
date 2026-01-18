import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'redacteur.dart';

class DatabaseManager {
  static final DatabaseManager instance = DatabaseManager._();
  DatabaseManager._();
  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _init();
    return _db!;
  }

  Future<Database> _init() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'redacteurs.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE redacteurs (id INTEGER PRIMARY KEY AUTOINCREMENT, nom TEXT NOT NULL, prenom TEXT NOT NULL, email TEXT NOT NULL)',
        );
      },
    );
  }

  Future<List<Redacteur>> getAllRedacteurs() async {
    final db = await database;
    final rows = await db.query('redacteurs', orderBy: 'id DESC');
    return rows.map((e) => Redacteur.fromMap(e)).toList();
  }

  Future<int> insertRedacteur(Redacteur r) async {
    final db = await database;
    return db.insert('redacteurs', r.toMap());
  }

  Future<int> updateRedacteur(Redacteur r) async {
    final db = await database;
    return db.update(
      'redacteurs',
      r.toMap(),
      where: 'id = ?',
      whereArgs: [r.id],
    );
  }

  Future<int> deleteRedacteur(int id) async {
    final db = await database;
    return db.delete(
      'redacteurs',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
