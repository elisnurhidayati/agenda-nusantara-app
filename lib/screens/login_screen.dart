import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import 'beranda_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  bool _loading = false;

  Future<void> _login() async {
    final user = _userCtrl.text.trim();
    final pass = _passCtrl.text;
    if (user.isEmpty || pass.isEmpty) {
      _showSnack('Username dan password wajib diisi!', Colors.orange);
      return;
    }

    setState(() => _loading = true);
    final data = await DBHelper.instance.getPengaturan();
    setState(() => _loading = false);

    if (!mounted) return;

    if (data != null &&
        user == data['username'] &&
        pass == data['password']) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => BerandaScreen(username: user),
        ),
      );
    } else {
      _showSnack('Username atau password salah!', Colors.red);
    }
  }

  void _showSnack(String msg, Color color) =>
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: color),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF8F9FA),
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo aplikasi
              Container(
                width: 100, height: 100,
                decoration: BoxDecoration(
                  color: const Color(0xFF6A9CFD),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.check_circle_outline,
                  color: Colors.white, size: 60,
                ),
              ),
              const SizedBox(height: 12),
              const Text('Agenda Nusantara',
                  style: TextStyle(
                      fontSize: 24, fontWeight: FontWeight.bold)),
              const Text('Kelola tugasmu, raih harimu',
                  style: TextStyle(color: Colors.grey, fontSize: 13)),
              const SizedBox(height: 40),

              // Field Username
              TextField(
                controller: _userCtrl,
                decoration: const InputDecoration(
                  labelText: 'USERNAME',
                  hintText: 'user',
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 16),

              // Field Password
              TextField(
                controller: _passCtrl,
                obscureText: _obscure,
                onSubmitted: (_) => _login(),
                decoration: InputDecoration(
                  labelText: 'PASSWORD',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscure ? Icons.visibility_off : Icons.visibility,
                    ),
                    onPressed: () =>
                        setState(() => _obscure = !_obscure),
                  ),
                ),
              ),
              const SizedBox(height: 28),

              // Tombol Login
              SizedBox(
                width: double.infinity, height: 50,
                child: FilledButton(
                  onPressed: _loading ? null : _login,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF6A9CFD),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  child: _loading
                      ? const SizedBox(
                          width: 20, height: 20,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                      : const Text('LOGIN',
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}