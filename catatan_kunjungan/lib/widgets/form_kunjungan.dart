import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../app_state.dart';
import '../models/catatan.dart';
import '../services/sync_service.dart';
import '../services/db_helper.dart';

Future<void> showFormKunjungan(BuildContext context, {Catatan? edit}) async {
  final judul = TextEditingController(text: edit?.judul);
  final isi = TextEditingController(text: edit?.isi);
  final key = GlobalKey<FormState>();

  final simpan = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(edit == null ? 'Catat Kunjungan' : 'Ubah Catatan'),
      content: Form(
        key: key,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: judul,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                labelText: 'Inisial warga (mis. S.A.)',
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
            ),
            TextFormField(
              controller: isi,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Hasil pemeriksaan (tensi, BB, dll.)',
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () {
            if (key.currentState!.validate()) Navigator.pop(ctx, true);
          },
          child: const Text('Simpan'),
        ),
      ],
    ),
  );

  if (simpan != true) return;
  final db = DbHelper.instance;

  if (edit == null) {
    await db.insert(
      Catatan(
        id: const Uuid().v4(),
        userId: supabase.auth.currentUser!.id,
        judul: judul.text.trim(),
        isi: isi.text.trim(),
        createdAt: DateTime.now().toUtc().toIso8601String(),
      ),
    );
  } else {
    await db.update(edit.id, judul.text.trim(), isi.text.trim());
  }
  dataVersion.value++;

  SyncService.sync().catchError((_) => '');

  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          edit == null
              ? 'Catatan tersimpan di perangkat'
              : 'Catatan diperbarui',
        ),
      ),
    );
  }
}
