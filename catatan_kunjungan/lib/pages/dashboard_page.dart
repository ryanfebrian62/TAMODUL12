import 'package:flutter/material.dart';
import '../app_state.dart';
import '../services/db_helper.dart';
import '../widgets/form_kunjungan.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = supabase.auth.currentUser!.id;
    return Scaffold(
      appBar: AppBar(title: const Text('Dasbor Kader')),
      body: ValueListenableBuilder<int>(
        valueListenable: dataVersion,
        builder: (_, __, ___) => FutureBuilder<Map<String, int>>(
          future: DbHelper.instance.stats(uid),
          builder: (_, snap) {
            final s = snap.data ?? {'hariIni': 0, 'tertunda': 0, 'total': 0};
            return ListView(padding: const EdgeInsets.all(16), children: [
              Row(children: [
                _kartu(context, 'Kunjungan hari ini', '${s['hariIni']}', Icons.home_work),
                const SizedBox(width: 12),
                _kartu(context, 'Catatan tertunda', '${s['tertunda']}', Icons.cloud_upload),
              ]),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () => showFormKunjungan(context),
                icon: const Icon(Icons.add),
                label: const Text('Catat Kunjungan Baru'),
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              ),
            ]);
          },
        ),
      ),
    );
  }

  Widget _kartu(BuildContext c, String label, String nilai, IconData ikon) => Expanded(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              Icon(ikon, size: 32),
              const SizedBox(height: 8),
              Text(nilai, style: Theme.of(c).textTheme.headlineMedium),
              Text(label, textAlign: TextAlign.center),
            ]),
          ),
        ),
      );
}