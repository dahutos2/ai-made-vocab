import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper._privateConstructor();
  static const _databaseName = 'vocabulary_note.db';
  static const _databaseVersion = 2;
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _databaseName);

    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE wordbooks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        isVisible INTEGER NOT NULL DEFAULT 1,
        orderIndex INTEGER NOT NULL DEFAULT 0
      );
    ''');

    await db.execute('''
      CREATE TABLE sections (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        wordbookId INTEGER,
        parentSectionId INTEGER,
        title TEXT NOT NULL,
        isVisible INTEGER NOT NULL DEFAULT 1,
        orderIndex INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY(wordbookId) REFERENCES wordbooks(id) ON DELETE CASCADE,
        FOREIGN KEY(parentSectionId) REFERENCES sections(id) ON DELETE CASCADE
      );
    ''');

    await db.execute('''
      CREATE TABLE words (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        wordbookId INTEGER,
        sectionId INTEGER,
        term TEXT,
        meaning TEXT,
        question TEXT,
        memo TEXT,
        isVisible INTEGER NOT NULL DEFAULT 1,
        orderIndex INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY(wordbookId) REFERENCES wordbooks(id) ON DELETE CASCADE,
        FOREIGN KEY(sectionId) REFERENCES sections(id) ON DELETE CASCADE
      );
    ''');

    await db.execute('''
      CREATE TABLE dummy_options (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        wordbookId INTEGER,
        sectionId INTEGER,
        optionText TEXT NOT NULL,
        FOREIGN KEY(wordbookId) REFERENCES wordbooks(id) ON DELETE CASCADE,
        FOREIGN KEY(sectionId) REFERENCES sections(id) ON DELETE CASCADE
      );
    ''');

    await db.execute('''
      CREATE TABLE quiz_settings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        wordbookId INTEGER,
        sectionId INTEGER,
        isRandom INTEGER NOT NULL DEFAULT 0,
        isReversed INTEGER NOT NULL DEFAULT 0,
        onlyVisible INTEGER NOT NULL DEFAULT 1,
        answerType TEXT NOT NULL DEFAULT 'multiple_choice',
        timeLimit INTEGER,
        questionCount INTEGER,
        FOREIGN KEY(wordbookId) REFERENCES wordbooks(id) ON DELETE CASCADE,
        FOREIGN KEY(sectionId) REFERENCES sections(id) ON DELETE CASCADE
      );
    ''');

    await db.execute('''
      CREATE TABLE app_settings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        settingKey TEXT NOT NULL UNIQUE,
        settingValue TEXT
      );
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute(
        'ALTER TABLE wordbooks ADD COLUMN orderIndex INTEGER NOT NULL DEFAULT 0',
      );
      await db.execute(
        'ALTER TABLE sections ADD COLUMN orderIndex INTEGER NOT NULL DEFAULT 0',
      );
      await db.execute(
        'ALTER TABLE words ADD COLUMN orderIndex INTEGER NOT NULL DEFAULT 0',
      );

      await db.execute('''
        CREATE TABLE quiz_settings (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          wordbookId INTEGER,
          sectionId INTEGER,
          isRandom INTEGER NOT NULL DEFAULT 0,
          isReversed INTEGER NOT NULL DEFAULT 0,
          onlyVisible INTEGER NOT NULL DEFAULT 1,
          answerType TEXT NOT NULL DEFAULT 'multiple_choice',
          timeLimit INTEGER,
          questionCount INTEGER,
          FOREIGN KEY(wordbookId) REFERENCES wordbooks(id) ON DELETE CASCADE,
          FOREIGN KEY(sectionId) REFERENCES sections(id) ON DELETE CASCADE
        );
      ''');

      await db.execute('''
        CREATE TABLE app_settings (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          settingKey TEXT NOT NULL UNIQUE,
          settingValue TEXT
        );
      ''');
    }
  }
}
