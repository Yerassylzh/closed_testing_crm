import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/my_app.dart';
import '../models/google_group.dart';
import '../models/developer.dart';
import '../models/developer_app.dart';
import '../models/mutual_testing.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'closed_testing_crm.db');

    return await openDatabase(
      path,
      version: 3,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE google_groups(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        link TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE my_apps(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        package_id TEXT NOT NULL,
        google_group_id INTEGER,
        status TEXT NOT NULL,
        testing_start_date TEXT,
        FOREIGN KEY (google_group_id) REFERENCES google_groups(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE developers(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        chat_link TEXT NOT NULL,
        notes TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE developer_apps(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        developer_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        link TEXT NOT NULL,
        FOREIGN KEY (developer_id) REFERENCES developers(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE mutual_testing(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        my_app_id INTEGER NOT NULL,
        developer_id INTEGER NOT NULL,
        screenshot_sent INTEGER NOT NULL DEFAULT 0,
        screenshot_sent_date TEXT,
        last_screenshot_date TEXT,
        FOREIGN KEY (my_app_id) REFERENCES my_apps(id),
        FOREIGN KEY (developer_id) REFERENCES developers(id)
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 3) {
      // Migration v2: recreate mutual_testing table with developer_id instead of developer_app_id
      await db.execute('DROP TABLE IF EXISTS mutual_testing');
      await db.execute('''
        CREATE TABLE mutual_testing(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          my_app_id INTEGER NOT NULL,
          developer_id INTEGER NOT NULL,
          screenshot_sent INTEGER NOT NULL DEFAULT 0,
          screenshot_sent_date TEXT,
          last_screenshot_date TEXT,
          FOREIGN KEY (my_app_id) REFERENCES my_apps(id),
          FOREIGN KEY (developer_id) REFERENCES developers(id)
        )
      ''');
    }
  }

  // Google Groups
  Future<int> insertGoogleGroup(GoogleGroup group) async {
    final db = await database;
    return await db.insert('google_groups', group.toMap());
  }

  Future<List<GoogleGroup>> getAllGoogleGroups() async {
    final db = await database;
    final maps = await db.query('google_groups', orderBy: 'name');
    return maps.map((m) => GoogleGroup.fromMap(m)).toList();
  }

  Future<GoogleGroup?> getGoogleGroup(int id) async {
    final db = await database;
    final maps = await db.query('google_groups', where: 'id = ?', whereArgs: [id]);
    if (maps.isNotEmpty) return GoogleGroup.fromMap(maps.first);
    return null;
  }

  Future<int> updateGoogleGroup(GoogleGroup group) async {
    final db = await database;
    return await db.update('google_groups', group.toMap(), where: 'id = ?', whereArgs: [group.id]);
  }

  Future<int> deleteGoogleGroup(int id) async {
    final db = await database;
    return await db.delete('google_groups', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteGroup(int id) async {
    return await deleteGoogleGroup(id);
  }

  // My Apps
  Future<int> insertMyApp(MyApp app) async {
    final db = await database;
    return await db.insert('my_apps', app.toMap());
  }

  Future<List<MyApp>> getAllMyApps() async {
    final db = await database;
    final maps = await db.query('my_apps', orderBy: 'name');
    return maps.map((m) => MyApp.fromMap(m)).toList();
  }

  Future<MyApp?> getMyApp(int id) async {
    final db = await database;
    final maps = await db.query('my_apps', where: 'id = ?', whereArgs: [id]);
    if (maps.isNotEmpty) return MyApp.fromMap(maps.first);
    return null;
  }

  Future<int> updateMyApp(MyApp app) async {
    final db = await database;
    return await db.update('my_apps', app.toMap(), where: 'id = ?', whereArgs: [app.id]);
  }

  Future<int> deleteMyApp(int id) async {
    final db = await database;
    return await db.delete('my_apps', where: 'id = ?', whereArgs: [id]);
  }

  // Developers
  Future<int> insertDeveloper(Developer dev) async {
    final db = await database;
    return await db.insert('developers', dev.toMap());
  }

  Future<List<Developer>> getAllDevelopers() async {
    final db = await database;
    final maps = await db.query('developers', orderBy: 'name');
    return maps.map((m) => Developer.fromMap(m)).toList();
  }

  Future<Developer?> getDeveloper(int id) async {
    final db = await database;
    final maps = await db.query('developers', where: 'id = ?', whereArgs: [id]);
    if (maps.isNotEmpty) return Developer.fromMap(maps.first);
    return null;
  }

  Future<int> updateDeveloper(Developer dev) async {
    final db = await database;
    return await db.update('developers', dev.toMap(), where: 'id = ?', whereArgs: [dev.id]);
  }

  Future<int> deleteDeveloper(int id) async {
    final db = await database;
    return await db.delete('developers', where: 'id = ?', whereArgs: [id]);
  }

  // Developer Apps
  Future<int> insertDeveloperApp(DeveloperApp app) async {
    final db = await database;
    return await db.insert('developer_apps', app.toMap());
  }

  Future<List<DeveloperApp>> getDeveloperApps(int developerId) async {
    final db = await database;
    final maps = await db.query('developer_apps', where: 'developer_id = ?', whereArgs: [developerId]);
    return maps.map((m) => DeveloperApp.fromMap(m)).toList();
  }

  Future<List<DeveloperApp>> getAllDeveloperApps() async {
    final db = await database;
    final maps = await db.query('developer_apps');
    return maps.map((m) => DeveloperApp.fromMap(m)).toList();
  }

  Future<DeveloperApp?> getDeveloperApp(int id) async {
    final db = await database;
    final maps = await db.query('developer_apps', where: 'id = ?', whereArgs: [id]);
    if (maps.isNotEmpty) return DeveloperApp.fromMap(maps.first);
    return null;
  }

  Future<int> updateDeveloperApp(DeveloperApp app) async {
    final db = await database;
    return await db.update('developer_apps', app.toMap(), where: 'id = ?', whereArgs: [app.id]);
  }

  Future<int> deleteDeveloperApp(int id) async {
    final db = await database;
    return await db.delete('developer_apps', where: 'id = ?', whereArgs: [id]);
  }

  // Mutual Testing
  Future<int> insertMutualTesting(MutualTesting mt) async {
    final db = await database;
    return await db.insert('mutual_testing', mt.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<MutualTesting>> getAllMutualTesting() async {
    final db = await database;
    final maps = await db.query('mutual_testing');
    return maps.map((m) => MutualTesting.fromMap(m)).toList();
  }

  Future<List<MutualTesting>> getMutualTestingForMyApp(int myAppId) async {
    final db = await database;
    final maps = await db.query('mutual_testing', where: 'my_app_id = ?', whereArgs: [myAppId]);
    return maps.map((m) => MutualTesting.fromMap(m)).toList();
  }

  Future<List<MutualTesting>> getMutualTestingForDeveloper(int developerId) async {
    final db = await database;
    final maps = await db.query('mutual_testing', where: 'developer_id = ?', whereArgs: [developerId]);
    return maps.map((m) => MutualTesting.fromMap(m)).toList();
  }

  Future<MutualTesting?> getMutualTesting(int id) async {
    final db = await database;
    final maps = await db.query('mutual_testing', where: 'id = ?', whereArgs: [id]);
    if (maps.isNotEmpty) return MutualTesting.fromMap(maps.first);
    return null;
  }

  Future<int> updateMutualTesting(MutualTesting mt) async {
    final db = await database;
    return await db.update('mutual_testing', mt.toMap(), where: 'id = ?', whereArgs: [mt.id]);
  }

  Future<int> deleteMutualTesting(int id) async {
    final db = await database;
    return await db.delete('mutual_testing', where: 'id = ?', whereArgs: [id]);
  }

  // Get pending screenshots grouped by developer (each developer appears once with all their apps)
  Future<List<Map<String, dynamic>>> getPendingScreenshotsGrouped(String today) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT 
        d.id as developer_id,
        d.name as developer_name,
        d.chat_link as developer_chat_link,
        GROUP_CONCAT(ma.id) as app_ids,
        GROUP_CONCAT(ma.name) as app_names,
        GROUP_CONCAT(ma.package_id) as app_packages,
        MAX(mt.last_screenshot_date) as last_screenshot_date,
        SUM(CASE WHEN mt.screenshot_sent = 0 OR mt.last_screenshot_date IS NULL OR mt.last_screenshot_date != ? THEN 1 ELSE 0 END) as pending_count
      FROM mutual_testing mt
      JOIN my_apps ma ON mt.my_app_id = ma.id
      JOIN developers d ON mt.developer_id = d.id
      WHERE mt.screenshot_sent = 0 
         OR mt.last_screenshot_date IS NULL 
         OR mt.last_screenshot_date != ?
      GROUP BY d.id, d.name, d.chat_link
      ORDER BY d.name
    ''', [today, today]);
    return result;
  }

  // Get all mutual testing entries for a developer (for marking screenshots sent)
  Future<List<MutualTesting>> getMutualTestingForDeveloperWithPending(String today, int developerId) async {
    final db = await database;
    final maps = await db.rawQuery('''
      SELECT mt.*
      FROM mutual_testing mt
      WHERE mt.developer_id = ?
        AND (mt.screenshot_sent = 0 OR mt.last_screenshot_date IS NULL OR mt.last_screenshot_date != ?)
    ''', [developerId, today]);
    return maps.map((m) => MutualTesting.fromMap(m)).toList();
  }

  // Reset all screenshots for a new day
  Future<void> resetDailyScreenshots() async {
    final db = await database;
    await db.update('mutual_testing', {'screenshot_sent': 0});
  }

  // Mark screenshot as sent
  Future<void> markScreenshotSent(int mutualTestingId, String date) async {
    final db = await database;
    await db.update('mutual_testing', {
      'screenshot_sent': 1,
      'screenshot_sent_date': date,
      'last_screenshot_date': date,
    }, where: 'id = ?', whereArgs: [mutualTestingId]);
  }

  // Get apps with their groups
  Future<List<Map<String, dynamic>>> getMyAppsWithGroups() async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT 
        ma.*,
        gg.name as group_name,
        gg.link as group_link
      FROM my_apps ma
      LEFT JOIN google_groups gg ON ma.google_group_id = gg.id
      ORDER BY ma.name
    ''');
    return result;
  }

  // Get mutual testing with full details grouped by developer
  Future<List<Map<String, dynamic>>> getMutualTestingGroupedByDeveloper() async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT 
        d.id as developer_id,
        d.name as developer_name,
        d.chat_link as developer_chat_link,
        GROUP_CONCAT(mt.id) as mt_ids,
        GROUP_CONCAT(ma.id) as app_ids,
        GROUP_CONCAT(ma.name) as app_names,
        GROUP_CONCAT(ma.package_id) as app_packages,
        GROUP_CONCAT(ma.status) as app_statuses,
        COUNT(DISTINCT ma.id) as app_count,
        SUM(CASE WHEN mt.screenshot_sent = 1 THEN 1 ELSE 0 END) as completed_count
      FROM developers d
      JOIN mutual_testing mt ON mt.developer_id = d.id
      JOIN my_apps ma ON mt.my_app_id = ma.id
      GROUP BY d.id, d.name, d.chat_link
      ORDER BY d.name
    ''');
    return result;
  }

  // Get mutual testing filtered by specific app (grouped by developer)
  Future<List<Map<String, dynamic>>> getMutualTestingByApp(int appId) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT 
        d.id as developer_id,
        d.name as developer_name,
        d.chat_link as developer_chat_link,
        ma.name as app_names,
        COUNT(DISTINCT ma.id) as app_count,
        SUM(CASE WHEN mt.screenshot_sent = 1 THEN 1 ELSE 0 END) as completed_count
      FROM mutual_testing mt
      JOIN my_apps ma ON mt.my_app_id = ma.id
      JOIN developers d ON mt.developer_id = d.id
      WHERE mt.my_app_id = ?
      GROUP BY d.id, d.name, d.chat_link
      ORDER BY d.name
    ''', [appId]);
    return result;
  }

  // Get all mutual testing entries for a specific developer (for deletion)
  Future<List<MutualTesting>> getAllMutualTestingForDeveloper(int developerId) async {
    final db = await database;
    final maps = await db.query('mutual_testing', where: 'developer_id = ?', whereArgs: [developerId]);
    return maps.map((m) => MutualTesting.fromMap(m)).toList();
  }
}
