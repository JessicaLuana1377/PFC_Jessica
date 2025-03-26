import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DB {
  DB._();

  static final DB instance = DB._();

  static Database? _database;

  get database async {
    if (_database != null) return _database;

    return await _initDatabase();
  }

  _initDatabase() async {
    return await openDatabase(
      join(await getDatabasesPath(), 'appData'),
      version: 1,
      onCreate: _onCreate,
    );
  }

  _onCreate(db, version) async {
    await db.execute(_projects);
    await db.execute(_experiments);
    await db.execute(_singleData);
    await db.execute(_dualData);
    await db.execute(_stringData);
    await db.execute(_calibrationData);
  }

  String get _projects => '''
  CREATE TABLE projects (
    id TEXT PRIMARY KEY,
    name TEXT,
    type TEXT,
    inCloud INTEGER,
    createdOn TEXT
    );
  ''';

  String get _experiments => '''
  CREATE TABLE experiments (
    id TEXT PRIMARY KEY,
    name TEXT,
    projectId TEXT,
    type TEXT,
    xUnit TEXT,
    yUnit TEXT,
    createdOn TEXT,
    calibrationId TEXT
    );
  ''';

  String get _singleData => '''
  CREATE TABLE singleData (
    id TEXT PRIMARY KEY,
    expId TEXT,
    time TEXT,
    yValue TEXT
    );
  ''';

  String get _dualData => '''
  CREATE TABLE dualData (
    id TEXT PRIMARY KEY,
    expId TEXT,
    time TEXT,
    xValue TEXT,
    yValue TEXT
    );
  ''';

  String get _stringData => '''
  CREATE TABLE stringData (
    id TEXT PRIMARY KEY,
    xLabel TEXT,
    yLabel TEXT,
    title TEXT
    );
  ''';

  String get _calibrationData => '''
  CREATE TABLE calibrationData (
    id TEXT PRIMARY KEY,
    type TEXT,
    gain TEXT,
    bias TEXT,
    windowLength TEXT,
    tau TEXT
    );
  ''';
}
