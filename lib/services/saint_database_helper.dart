import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import '../models/saint_model.dart';

class SaintDatabaseHelper {
  static final SaintDatabaseHelper instance = SaintDatabaseHelper._privateConstructor();
  static Database? _database;

  SaintDatabaseHelper._privateConstructor();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, "daily_saints.db");

    if (!await databaseExists(path)) {
      try {
        ByteData data = await rootBundle.load(join("assets", "database", "daily_saints.db"));
        List<int> bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
        await File(path).writeAsBytes(bytes);
      } catch (e) {
        print("Error copying saint database: $e");
      }
    }
    return await openDatabase(path, version: 1);
  }

  // 1. Get Daily Saint (For Home Screen)
  Future<Saint?> getSaintByDate(String dateId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'saints',
      where: 'date_id = ?',
      whereArgs: [dateId],
    );
    if (maps.isNotEmpty) return Saint.fromMap(maps.first);
    return null;
  }

  // 2. Get Saint Detail (For Detail Screen)
  Future<Saint?> getSaintById(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'saints',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) return Saint.fromMap(maps.first);
    return null;
  }

  // 3. Get All Saints (For List Screens)
  // Returns List<Map> to be compatible with your existing list logic, 
  // or you can change your UI to use List<Saint> objects.
  Future<List<Map<String, dynamic>>> getAllSaints() async {
    final db = await database;
    // Sort by date_id so they appear Jan 1 -> Dec 31
    return await db.query('saints', orderBy: 'date_id ASC');
  }
}