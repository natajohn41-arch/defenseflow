// lib/services/database/local_db.dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:async';

class LocalDatabase {
  static final LocalDatabase _instance = LocalDatabase._internal();
  static Database? _database;
  
  static const String _dbName = 'defenseflow.db';
  static const int _dbVersion = 2; // Version augmentée pour les nouvelles tables
  
  factory LocalDatabase() {
    return _instance;
  }
  
  LocalDatabase._internal();
  
  Future<Database> get database async {
    if (_database != null && _database!.isOpen) return _database!;
    
    _database = await _initDatabase();
    return _database!;
  }
  
  Future<Database> _initDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, _dbName);
    
    return await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
      onDowngrade: onDatabaseDowngradeDelete,
    );
  }
  
  Future<void> _onCreate(Database db, int version) async {
    await _createTables(db);
    await _createIndexes(db);
  }
  
  Future<void> _createTables(Database db) async {
    // Table pour le cache des étudiants
    await db.execute('''
      CREATE TABLE IF NOT EXISTS students_cache (
        id TEXT PRIMARY KEY,
        student_number TEXT UNIQUE,
        first_name TEXT NOT NULL,
        last_name TEXT NOT NULL,
        email TEXT NOT NULL,
        phone TEXT,
        program TEXT,
        level TEXT,
        promotion_year INTEGER,
        average_grade REAL,
        profile_picture_url TEXT,
        is_active INTEGER DEFAULT 1,
        created_at TEXT,
        updated_at TEXT,
        last_sync TEXT DEFAULT CURRENT_TIMESTAMP
      )
    ''');
    
    // Table pour le cache des professeurs
    await db.execute('''
      CREATE TABLE IF NOT EXISTS professors_cache (
        id TEXT PRIMARY KEY,
        first_name TEXT NOT NULL,
        last_name TEXT NOT NULL,
        email TEXT NOT NULL,
        phone TEXT,
        department TEXT,
        title TEXT,
        office_number TEXT,
        is_active INTEGER DEFAULT 1,
        created_at TEXT,
        updated_at TEXT,
        last_sync TEXT DEFAULT CURRENT_TIMESTAMP
      )
    ''');
    
    // Table pour le cache des salles
    await db.execute('''
      CREATE TABLE IF NOT EXISTS rooms_cache (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        building TEXT,
        capacity INTEGER NOT NULL,
        equipment TEXT, -- JSON array of equipment
        is_available INTEGER DEFAULT 1,
        photo_url TEXT,
        description TEXT,
        created_at TEXT,
        updated_at TEXT,
        last_sync TEXT DEFAULT CURRENT_TIMESTAMP
      )
    ''');
    
    // Table pour le cache des soutenances
    await db.execute('''
      CREATE TABLE IF NOT EXISTS defenses_cache (
        id TEXT PRIMARY KEY,
        thesis_title TEXT NOT NULL,
        scheduled_date TEXT NOT NULL,
        duration INTEGER NOT NULL,
        status TEXT NOT NULL,
        defense_type TEXT,
        student_id TEXT,
        room_id TEXT,
        jury_ids TEXT, -- JSON array of jury IDs
        notes TEXT,
        created_at TEXT,
        updated_at TEXT,
        last_sync TEXT DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (student_id) REFERENCES students_cache(id) ON DELETE CASCADE,
        FOREIGN KEY (room_id) REFERENCES rooms_cache(id) ON DELETE SET NULL
      )
    ''');
    
    // Table pour le cache des thèses/mémoires
    await db.execute('''
      CREATE TABLE IF NOT EXISTS theses_cache (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        student_id TEXT NOT NULL,
        supervisor_id TEXT,
        file_path TEXT,
        file_size INTEGER,
        upload_date TEXT,
        status TEXT NOT NULL,
        grade REAL,
        defense_date TEXT,
        created_at TEXT,
        updated_at TEXT,
        last_sync TEXT DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (student_id) REFERENCES students_cache(id) ON DELETE CASCADE,
        FOREIGN KEY (supervisor_id) REFERENCES professors_cache(id) ON DELETE SET NULL
      )
    ''');
    
    // Table pour les favoris
    await db.execute('''
      CREATE TABLE IF NOT EXISTS favorites (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        item_type TEXT NOT NULL, -- 'student', 'professor', 'room', 'defense'
        item_id TEXT NOT NULL,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,
        UNIQUE(item_type, item_id)
      )
    ''');
    
    // Table pour l'historique de recherche
    await db.execute('''
      CREATE TABLE IF NOT EXISTS search_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        query TEXT NOT NULL,
        type TEXT NOT NULL, -- 'students', 'defenses', 'rooms'
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,
        search_count INTEGER DEFAULT 1
      )
    ''');
    
    // Table pour les données utilisateur offline
    await db.execute('''
      CREATE TABLE IF NOT EXISTS offline_data (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        data_type TEXT NOT NULL,
        action TEXT NOT NULL, -- 'create', 'update', 'delete'
        data TEXT NOT NULL, -- JSON data
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,
        synced INTEGER DEFAULT 0
      )
    ''');
  }
  
  Future<void> _createIndexes(Database db) async {
    // Indexes pour améliorer les performances
    await db.execute('CREATE INDEX IF NOT EXISTS idx_students_email ON students_cache(email)');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_students_program ON students_cache(program)');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_defenses_date ON defenses_cache(scheduled_date)');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_defenses_status ON defenses_cache(status)');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_rooms_building ON rooms_cache(building)');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_rooms_available ON rooms_cache(is_available)');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_favorites_type ON favorites(item_type)');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_search_type ON search_history(type)');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_offline_synced ON offline_data(synced)');
  }
  
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Migration de la version 1 à 2
      await db.execute('ALTER TABLE defenses_cache ADD COLUMN defense_type TEXT');
      await db.execute('ALTER TABLE theses_cache ADD COLUMN defense_date TEXT');
    }
  }
  
  // Méthodes génériques CRUD
  Future<int> insert(String table, Map<String, dynamic> data) async {
    final db = await database;
    try {
      return await db.insert(
        table,
        data,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      print('❌ Error inserting into $table: $e');
      rethrow;
    }
  }
  
  Future<List<Map<String, dynamic>>> query(
    String table, {
    String? where,
    List<Object?>? whereArgs,
    String? orderBy,
    int? limit,
    int? offset,
    List<String>? columns,
  }) async {
    final db = await database;
    try {
      return await db.query(
        table,
        where: where,
        whereArgs: whereArgs,
        orderBy: orderBy,
        limit: limit,
        offset: offset,
        columns: columns,
      );
    } catch (e) {
      print('❌ Error querying $table: $e');
      rethrow;
    }
  }
  
  Future<int> update(
    String table,
    Map<String, dynamic> data, {
    String? where,
    List<Object?>? whereArgs,
  }) async {
    final db = await database;
    try {
      return await db.update(
        table,
        data,
        where: where,
        whereArgs: whereArgs,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      print('❌ Error updating $table: $e');
      rethrow;
    }
  }
  
  Future<int> delete(
    String table, {
    String? where,
    List<Object?>? whereArgs,
  }) async {
    final db = await database;
    try {
      return await db.delete(
        table,
        where: where,
        whereArgs: whereArgs,
      );
    } catch (e) {
      print('❌ Error deleting from $table: $e');
      rethrow;
    }
  }
  
  Future<int> clearTable(String table) async {
    final db = await database;
    try {
      return await db.delete(table);
    } catch (e) {
      print('❌ Error clearing table $table: $e');
      rethrow;
    }
  }
  
  // Méthodes spécifiques
  Future<void> saveStudents(List<Map<String, dynamic>> students) async {
    final db = await database;
    final batch = db.batch();
    
    for (final student in students) {
      batch.insert(
        'students_cache',
        student,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    
    await batch.commit(noResult: true);
  }
  
  Future<void> saveDefenses(List<Map<String, dynamic>> defenses) async {
    final db = await database;
    final batch = db.batch();
    
    for (final defense in defenses) {
      batch.insert(
        'defenses_cache',
        defense,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    
    await batch.commit(noResult: true);
  }
  
  Future<void> saveRooms(List<Map<String, dynamic>> rooms) async {
    final db = await database;
    final batch = db.batch();
    
    for (final room in rooms) {
      batch.insert(
        'rooms_cache',
        room,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    
    await batch.commit(noResult: true);
  }
  
  Future<void> addToFavorites(String itemType, String itemId) async {
    final db = await database;
    await db.insert(
      'favorites',
      {
        'item_type': itemType,
        'item_id': itemId,
        'created_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
  
  Future<void> removeFromFavorites(String itemType, String itemId) async {
    final db = await database;
    await db.delete(
      'favorites',
      where: 'item_type = ? AND item_id = ?',
      whereArgs: [itemType, itemId],
    );
  }
  
  Future<bool> isFavorite(String itemType, String itemId) async {
    final db = await database;
    final result = await db.query(
      'favorites',
      where: 'item_type = ? AND item_id = ?',
      whereArgs: [itemType, itemId],
      limit: 1,
    );
    return result.isNotEmpty;
  }
  
  Future<List<Map<String, dynamic>>> getFavorites(String itemType) async {
    final db = await database;
    return await db.rawQuery('''
      SELECT f.*, 
        CASE 
          WHEN f.item_type = 'student' THEN s.first_name || ' ' || s.last_name
          WHEN f.item_type = 'professor' THEN p.first_name || ' ' || p.last_name
          WHEN f.item_type = 'room' THEN r.name
          WHEN f.item_type = 'defense' THEN d.thesis_title
          ELSE ''
        END as display_name
      FROM favorites f
      LEFT JOIN students_cache s ON f.item_type = 'student' AND f.item_id = s.id
      LEFT JOIN professors_cache p ON f.item_type = 'professor' AND f.item_id = p.id
      LEFT JOIN rooms_cache r ON f.item_type = 'room' AND f.item_id = r.id
      LEFT JOIN defenses_cache d ON f.item_type = 'defense' AND f.item_id = d.id
      WHERE f.item_type = ?
      ORDER BY f.created_at DESC
    ''', [itemType]);
  }
  
  Future<void> addSearchHistory(String query, String type) async {
    final db = await database;
    
    // Vérifier si la requête existe déjà
    final existing = await db.query(
      'search_history',
      where: 'query = ? AND type = ?',
      whereArgs: [query, type],
    );
    
    if (existing.isNotEmpty) {
      // Mettre à jour le compteur
      await db.rawUpdate('''
        UPDATE search_history 
        SET search_count = search_count + 1, 
            created_at = ?
        WHERE query = ? AND type = ?
      ''', [DateTime.now().toIso8601String(), query, type]);
    } else {
      // Insérer nouvelle entrée
      await db.insert('search_history', {
        'query': query,
        'type': type,
        'created_at': DateTime.now().toIso8601String(),
        'search_count': 1,
      });
    }
    
    // Garder seulement les 20 dernières recherches
    await db.rawDelete('''
      DELETE FROM search_history 
      WHERE id NOT IN (
        SELECT id FROM search_history 
        WHERE type = ? 
        ORDER BY created_at DESC 
        LIMIT 20
      )
    ''', [type]);
  }
  
  Future<List<Map<String, dynamic>>> getSearchHistory(String type) async {
    final db = await database;
    return await db.query(
      'search_history',
      where: 'type = ?',
      whereArgs: [type],
      orderBy: 'created_at DESC',
      limit: 10,
    );
  }
  
  Future<void> clearSearchHistory({String? type}) async {
    final db = await database;
    if (type != null) {
      await db.delete(
        'search_history',
        where: 'type = ?',
        whereArgs: [type],
      );
    } else {
      await db.delete('search_history');
    }
  }
  
  Future<void> saveOfflineData(String dataType, String action, String data) async {
    final db = await database;
    await db.insert('offline_data', {
      'data_type': dataType,
      'action': action,
      'data': data,
      'created_at': DateTime.now().toIso8601String(),
      'synced': 0,
    });
  }
  
  Future<List<Map<String, dynamic>>> getPendingSyncData() async {
    final db = await database;
    return await db.query(
      'offline_data',
      where: 'synced = ?',
      whereArgs: [0],
      orderBy: 'created_at ASC',
    );
  }
  
  Future<void> markAsSynced(int id) async {
    final db = await database;
    await db.update(
      'offline_data',
      {'synced': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
  
  Future<void> clearSyncedData() async {
    final db = await database;
    await db.delete(
      'offline_data',
      where: 'synced = ?',
      whereArgs: [1],
    );
  }
  
  Future<int> getDatabaseSize() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, _dbName);
    
    try {
      final file = await File(path).exists();
      if (!file) return 0;
      
      final length = await File(path).length();
      return length;
    } catch (e) {
      return 0;
    }
  }
  
  Future<void> vacuumDatabase() async {
    final db = await database;
    await db.execute('VACUUM');
  }
  
  Future<void> close() async {
    if (_database != null && _database!.isOpen) {
      await _database!.close();
      _database = null;
    }
  }
}