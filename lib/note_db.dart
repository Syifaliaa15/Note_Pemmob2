import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'note.dart'; // Rujukan model Note Anda

class NoteDb {
  // Singleton pattern sesuai rujukan Anda
  NoteDb._();
  static final NoteDb instance = NoteDb._();

  static const _dbName = 'notes.db';
  static const _dbVersion = 1;
  static const table = 'notes';

  Database? _db;

  // Getter untuk database
  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  // Inisialisasi database lokal
  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
    );
  }

  // Membuat tabel sesuai struktur model Note Anda
  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $table (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        content TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        deadline TEXT
      )
    ''');
  }

  // CREATE: Menambah catatan ke database lokal
  Future<int> create(Note note) async {
    final db = await instance.database;
    return await db.insert(table, note.toMap());
  }

  // READ: Mengambil semua catatan
  Future<List<Note>> readAllNotes() async {
    final db = await instance.database;
    final result = await db.query(table, orderBy: 'createdAt DESC');

    return result.map((json) => Note.fromMap(json, id: json['id'] as int)).toList();
  }

  // UPDATE: Mengubah catatan
  Future<int> update(Note note) async {
    final db = await instance.database;
    return await db.update(
      table,
      note.toMap(),
      where: 'id = ?',
      whereArgs: [note.id],
    );
  }

  // DELETE: Menghapus catatan
  Future<int> delete(int id) async {
    final db = await instance.database;
    return await db.delete(
      table,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Menutup database
  Future close() async {
    final db = await instance.database;
    db.close();
  }
}