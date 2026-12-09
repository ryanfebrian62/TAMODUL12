import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final supabase = Supabase.instance.client;

/// Naikkan nilainya setiap data lokal berubah agar halaman me-refresh.
final dataVersion = ValueNotifier<int>(0);

final themeNotifier = ValueNotifier<ThemeMode>(ThemeMode.light);

Future<void> loadTheme() async {
  final p = await SharedPreferences.getInstance();
  themeNotifier.value = (p.getBool('dark') ?? false) ? ThemeMode.dark : ThemeMode.light;
}

Future<void> setDark(bool v) async {
  themeNotifier.value = v ? ThemeMode.dark : ThemeMode.light;
  final p = await SharedPreferences.getInstance();
  await p.setBool('dark', v);
}