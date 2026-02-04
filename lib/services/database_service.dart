import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import '../models/service.dart';

class DatabaseService {
  static DatabaseService? _instance;
  Database? _database;

  DatabaseService._internal();

  static DatabaseService get instance {
    _instance ??= DatabaseService._internal();
    return _instance!;
  }

  Future<void> init() async {
    final directory = await getApplicationDocumentsDirectory();
    final path = '$directory/antrian_kiosk.db';
    
    _database = await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE services (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        prefix TEXT NOT NULL,
        digit_count INTEGER NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 1,
        icon_path TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');

    // Insert default settings
    await db.insert('settings', {
      'key': 'server_url',
      'value': 'http://localhost:8080',
    });
  }

  Future<List<Service>> getServices() async {
    if (_database == null) return [];
    
    final List<Map<String, dynamic>> maps = await _database!.query('services');
    return maps.map((map) => Service.fromJson(map)).toList();
  }

  Future<void> saveServices(List<Service> services) async {
    if (_database == null) return;
    
    final batch = _database!.batch();
    
    // Clear existing services
    await _database!.delete('services');
    
    // Insert new services
    for (final service in services) {
      batch.insert('services', service.toJson());
    }
    
    await batch.commit();
  }



  Future<String?> getSetting(String key) async {
    if (_database == null) return null;
    
    final List<Map<String, dynamic>> maps = await _database!.query(
      'settings',
      where: 'key = ?',
      whereArgs: [key],
    );
    
    if (maps.isNotEmpty) {
      return maps.first['value'] as String?;
    }
    
    return null;
  }

  Future<void> saveSetting(String key, String value) async {
    if (_database == null) return;
    
    await _database!.insert(
      'settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<DateTime?> getLastSyncTime() async {
    final syncTime = await getSetting('last_sync_time');
    if (syncTime != null) {
      return DateTime.parse(syncTime);
    }
    return null;
  }

  Future<void> updateLastSyncTime() async {
    await saveSetting('last_sync_time', DateTime.now().toIso8601String());
  }

  Future<bool> hasServices() async {
    if (_database == null) return false;
    
    final result = await _database!.rawQuery('SELECT COUNT(*) as count FROM services');
    final count = result.first['count'] as int;
    return count > 0;
  }

  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}