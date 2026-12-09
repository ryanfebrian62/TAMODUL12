import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/catatan.dart';

class DbHelper {
  DbHelper._();
  static final instance = DbHelper._();
  Database? _db;

  Future<Database> get db async => _db ??= await _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'kunjungan.db');
    return openDatabase(path, version: 1, onCreate: (d, _) async {
      await d.execute('''
        CREATE TABLE catatan(
          id TEXT PRIMARY KEY,
          user_id TEXT NOT NULL,
          judul TEXT NOT NULL,
          isi TEXT NOT NULL,
          created_at TEXT NOT NULL,
          is_synced INTEGER NOT NULL DEFAULT 0,
          is_deleted INTEGER NOT NULL DEFAULT 0
        )''');
    });
  }

  /// Daftar catatan aktif milik satu kader, dengan pencarian nama/catatan.
  Future<List<Catatan>> list(String uid, {String q = ''}) async {
    final d = await db;
    final like = '%$q%';
    final rows = await d.query('catatan',
        where: 'user_id = ? AND is_deleted = 0 AND (judul LIKE ? OR isi LIKE ?)',
        whereArgs: [uid, like, like],
        orderBy: 'created_at DESC');
    return rows.map(Catatan.fromMap).toList();
  }

  Future<void> insert(Catatan c) async =>
      (await db).insert('catatan', c.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);

  Future<void> update(String id, String judul, String isi) async =>
      (await db).update('catatan', {'judul': judul, 'isi': isi, 'is_synced': 0},
          where: 'id = ?', whereArgs: [id]);

  /// Soft delete supaya bisa di-Undo dan penghapusan ikut tersinkron.
  Future<void> setDeleted(String id, bool v) async =>
      (await db).update('catatan', {'is_deleted': v ? 1 : 0, 'is_synced': 0},
          where: 'id = ?', whereArgs: [id]);

  Future<List<Catatan>> pending(String uid) async {
    final rows = await (await db)
        .query('catatan', where: 'user_id = ? AND is_synced = 0', whereArgs: [uid]);
    return rows.map(Catatan.fromMap).toList();
  }

  Future<void> markSynced(String id) async =>
      (await db).update('catatan', {'is_synced': 1}, where: 'id = ?', whereArgs: [id]);

  Future<void> hardDelete(String id) async =>
      (await db).delete('catatan', where: 'id = ?', whereArgs: [id]);

  Future<void> insertIfAbsent(Catatan c) async =>
      (await db).insert('catatan', c.toMap(), conflictAlgorithm: ConflictAlgorithm.ignore);

  /// {hariIni, tertunda, total}
  Future<Map<String, int>> stats(String uid) async {
    final all = await list(uid);
    final now = DateTime.now();
    final hariIni = all.where((c) {
      final t = DateTime.parse(c.createdAt).toLocal();
      return t.year == now.year && t.month == now.month && t.day == now.day;
    }).length;
    final tertunda = (await pending(uid)).length;
    return {'hariIni': hariIni, 'tertunda': tertunda, 'total': all.length};
  }
}