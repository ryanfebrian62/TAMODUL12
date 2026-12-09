import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../app_state.dart';
import '../models/catatan.dart';
import '../services/db_helper.dart';
import '../widgets/form_kunjungan.dart';

class CatatanPage extends StatefulWidget {
  const CatatanPage({super.key});
  @override
  State<CatatanPage> createState() => _CatatanPageState();
}

class _CatatanPageState extends State<CatatanPage> {
  String _q = '';
  List<Catatan> _data = [];

  @override
  void initState() {
    super.initState();
    dataVersion.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    dataVersion.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final uid = supabase.auth.currentUser!.id;
    final r = await DbHelper.instance.list(uid, q: _q);
    if (mounted) setState(() => _data = r);
  }

  Future<void> _hapus(Catatan c) async {
    await DbHelper.instance.setDeleted(c.id, true);
    dataVersion.value++;
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text('Catatan ${c.judul} dihapus'),
        action: SnackBarAction(
          label: 'URUNGKAN',
          onPressed: () async {
            await DbHelper.instance.setDeleted(c.id, false);
            dataVersion.value++;
          },
        ),
      ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Catatan Kunjungan')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showFormKunjungan(context),
        child: const Icon(Icons.add),
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Cari inisial / catatan',
                border: OutlineInputBorder()),
            onChanged: (v) {
              _q = v;
              _load();
            },
          ),
        ),
        Expanded(
          child: _data.isEmpty
              ? const Center(child: Text('Belum ada catatan'))
              : ListView.builder(
                  itemCount: _data.length,
                  itemBuilder: (_, i) {
                    final c = _data[i];
                    final tgl = DateFormat('d MMM y, HH:mm', 'id')
                        .format(DateTime.parse(c.createdAt).toLocal());
                    return ListTile(
                      leading: CircleAvatar(child: Text(c.judul.characters.first)),
                      title: Text(c.judul),
                      subtitle: Text('${c.isi}\n$tgl', maxLines: 3),
                      isThreeLine: true,
                      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(c.isSynced ? Icons.cloud_done : Icons.cloud_off,
                            size: 18, color: c.isSynced ? Colors.green : Colors.orange),
                        IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => _hapus(c)),
                      ]),
                      onTap: () => showFormKunjungan(context, edit: c),
                    );
                  },
                ),
        ),
      ]),
    );
  }
}