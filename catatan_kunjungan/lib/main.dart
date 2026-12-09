import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app_state.dart';
import 'pages/home_shell.dart';
import 'pages/login_page.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

Future<void> main() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: binding);

  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }

  await Supabase.initialize(
    url: 'https://tefbgyptzawohrfwglul.supabase.co',
    anonKey: 'sb_publishable_JCJVj4b0MeqIFlu2hoo34g_lz49islS',
  );

  await initializeDateFormatting('id'); // <- tambahan
  await loadTheme();

  FlutterNativeSplash.remove();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (_, mode, __) => MaterialApp(
        title: 'Catatan Kunjungan',
        debugShowCheckedModeBanner: false,
        themeMode: mode,
        theme: ThemeData(colorSchemeSeed: Colors.green, useMaterial3: true),
        darkTheme: ThemeData(
          colorSchemeSeed: Colors.green,
          brightness: Brightness.dark,
          useMaterial3: true,
        ),
        home: const AuthGate(),
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: supabase.auth.onAuthStateChange,
      builder: (_, __) {
        final session = supabase.auth.currentSession;
        if (session == null) return const LoginPage();
        // ValueKey: ganti kader => seluruh state halaman dibuat ulang (data tidak bocor)
        return HomeShell(key: ValueKey(session.user.id));
      },
    );
  }
}
