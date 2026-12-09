import '../app_state.dart';
import '../models/catatan.dart';
import 'db_helper.dart';

class SyncService {
  /// Kirim data tertunda, lalu tarik data yang belum ada di perangkat.
  static Future<String> sync() async {
    final uid = supabase.auth.currentUser!.id;
    final db = DbHelper.instance;

    final pending = await db.pending(uid);
    for (final c in pending) {
      if (c.isDeleted) {
        await supabase.from('catatan').delete().eq('id', c.id);
        await db.hardDelete(c.id);
      } else {
        await supabase.from('catatan').upsert(c.toRemote());
        await db.markSynced(c.id);
      }
    }

    final remote = await supabase.from('catatan').select();
    for (final r in remote) {
      await db.insertIfAbsent(Catatan.fromRemote(r));
    }

    dataVersion.value++;
    return '${pending.length} catatan berhasil disinkronkan';
  }
}