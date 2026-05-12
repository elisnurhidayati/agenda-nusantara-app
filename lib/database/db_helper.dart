import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/tugas.dart';

class DBHelper {
  // Singleton — satu instance untuk seluruh app
  static final DBHelper instance = DBHelper._init();
  static Database? _db;
  DBHelper._init();

  Future<Database> get database async {
    _db ??= await _initDB();
    return _db!;
  }

  // ── Inisialisasi: buat file DB jika belum ada ──
  Future<Database> _initDB() async {
    final dbPath = join(await getDatabasesPath(), 'agenda_nusantara.db');
    return openDatabase(
      dbPath,
      version: 1,
      onCreate: _createTables,
    );
  }

  // ── DDL: buat semua tabel sesuai schema yang sudah didesain ──
  Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE tugas (
        id                  INTEGER PRIMARY KEY AUTOINCREMENT,
        judul               TEXT    NOT NULL,
        deskripsi           TEXT,
        tanggal_jatuh_tempo TEXT    NOT NULL,
        kategori            TEXT    NOT NULL,
        selesai             INTEGER NOT NULL DEFAULT 0,
        tanggal_selesai     TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE pengaturan (
        id       INTEGER PRIMARY KEY,
        username TEXT    NOT NULL,
        password TEXT    NOT NULL
      )
    ''');

    // Seed data awal: username & password default = 'user'
    await db.insert('pengaturan', {
      'id': 1,
      'username': 'user',
      'password': 'user',
    });
  }

  // ════════════════ CRUD: TUGAS ════════════════

  // INSERT tugas baru → return id baris baru
  Future<int> insertTugas(Tugas t) async =>
      (await database).insert('tugas', t.toMap());

  // SELECT semua tugas, urut terbaru di atas
  Future<List<Tugas>> getAllTugas() async {
    final rows = await (await database)
        .query('tugas', orderBy: 'id DESC');
    return rows.map(Tugas.fromMap).toList();
  }

  // SELECT COUNT tugas selesai
  Future<int> countSelesai() async {
    final result = await (await database).rawQuery(
      'SELECT COUNT(*) AS c FROM tugas WHERE selesai = 1',
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // SELECT COUNT tugas belum selesai
  Future<int> countBelumSelesai() async {
    final result = await (await database).rawQuery(
      'SELECT COUNT(*) AS c FROM tugas WHERE selesai = 0',
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // SELECT jumlah tugas selesai per hari (untuk grafik beranda)
  Future<Map<String, int>> getTugasSelesaiPerHari() async {
    final rows = await (await database).rawQuery('''
      SELECT tanggal_selesai, COUNT(*) AS total
      FROM   tugas
      WHERE  selesai = 1 AND tanggal_selesai IS NOT NULL
      GROUP  BY tanggal_selesai
      ORDER  BY tanggal_selesai
    ''');
    return {
      for (var r in rows)
        r['tanggal_selesai'] as String: r['total'] as int
    };
  }

  // UPDATE status selesai (toggle 0 ↔ 1)
  Future<int> toggleSelesai(int id, int status, String? tglSelesai) async =>
      (await database).update(
        'tugas',
        {'selesai': status, 'tanggal_selesai': tglSelesai},
        where: 'id = ?',
        whereArgs: [id],
      );

  // ════════════════ CRUD: PENGATURAN ════════════════

  // SELECT pengaturan (selalu id = 1)
  Future<Map<String, dynamic>?> getPengaturan() async {
    final rows = await (await database)
        .query('pengaturan', where: 'id = 1');
    return rows.isNotEmpty ? rows.first : null;
  }

  // Verifikasi password saat ini
  Future<bool> cekPassword(String pw) async {
    final data = await getPengaturan();
    return data != null && data['password'] == pw;
  }

  // UPDATE password baru
  Future<int> updatePassword(String pwBaru) async =>
      (await database).update(
        'pengaturan',
        {'password': pwBaru},
        where: 'id = 1',
      );
}