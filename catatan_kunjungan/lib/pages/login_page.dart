import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../app_state.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _daftar = false, _loading = false;

  Future<void> _submit() async {
    setState(() => _loading = true);
    try {
      if (_daftar) {
        await supabase.auth.signUp(email: _email.text.trim(), password: _pass.text);
      } else {
        await supabase.auth.signInWithPassword(
            email: _email.text.trim(), password: _pass.text);
      }
    } on AuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(children: [
              const Icon(Icons.health_and_safety, size: 80, color: Colors.green),
              const SizedBox(height: 8),
              Text('Layanan Kesehatan Kelurahan',
                  style: Theme.of(context).textTheme.titleLarge),
              const Text('Login Kader Kesehatan'),
              const SizedBox(height: 24),
              TextField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                      labelText: 'Email', border: OutlineInputBorder())),
              const SizedBox(height: 12),
              TextField(
                  controller: _pass,
                  obscureText: true,
                  decoration: const InputDecoration(
                      labelText: 'Kata sandi', border: OutlineInputBorder())),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _loading ? null : _submit,
                  child: Text(_loading ? 'Memproses...' : (_daftar ? 'Daftar' : 'Masuk')),
                ),
              ),
              TextButton(
                  onPressed: () => setState(() => _daftar = !_daftar),
                  child: Text(_daftar ? 'Sudah punya akun? Masuk' : 'Belum punya akun? Daftar')),
            ]),
          ),
        ),
      ),
    );
  }
}