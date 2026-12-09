import 'package:flutter/material.dart';
import '../app_state.dart';
import '../services/db_helper.dart';
import '../services/sync_service.dart';

class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key});
  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  bool _syncing = false;

  Future<void> _sync() async {
    setState(() => _syncing = true);
    String pesan;
    try {
      pesan = await SyncService.sync().timeout(const Duration(seconds: 15));
    } catch (e) {
      debugPrint('SYNC ERROR: $e');
      pesan = 'Sinkronisasi gagal: $e';
    }
    if (!mounted) return;
    setState(() => _syncing = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
  }

  @override
  Widget build(BuildContext context) {
    final user = supabase.auth.currentUser!;
    return Scaffold(
      appBar: AppBar(title: const Text('Profil Kader')),
      body: ValueListenableBuilder<int>(
        valueListenable: dataVersion,
        builder: (_, __, ___) => FutureBuilder<Map<String, int>>(
          future: DbHelper.instance.stats(user.id),
          builder: (_, snap) {
            final s = snap.data ?? {'hariIni': 0, 'tertunda': 0, 'total': 0};
            return ListView(
              children: [
                ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(user.email ?? '-'),
                  subtitle: const Text('Kader Kesehatan'),
                ),
                const Divider(),
                ListTile(
                  title: const Text('Total catatan (SQLite lokal)'),
                  trailing: Text('${s['total']}'),
                ),
                ListTile(
                  title: const Text('Belum tersinkron'),
                  trailing: Text('${s['tertunda']}'),
                ),
                ListTile(
                  title: const Text('Sinkronkan sekarang'),
                  leading: _syncing
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.sync),
                  onTap: _syncing ? null : _sync,
                ),
                ValueListenableBuilder<ThemeMode>(
                  valueListenable: themeNotifier,
                  builder: (_, m, __) => SwitchListTile(
                    title: const Text('Mode gelap'),
                    value: m == ThemeMode.dark,
                    onChanged: setDark,
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.logout),
                  title: const Text('Keluar'),
                  onTap: () => supabase.auth.signOut(),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
