import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import 'login_screen.dart';

class PengaturanScreen extends StatefulWidget {
  const PengaturanScreen({super.key});
  @override
  State<PengaturanScreen> createState() => _PengaturanScreenState();
}

class _PengaturanScreenState extends State<PengaturanScreen> {
  final _oldCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  bool _saving = false;

  bool _obscureOld = true;
  bool _obscureNew = true;

  Future<void> _simpanPassword() async {
    if (_oldCtrl.text.isEmpty || _newCtrl.text.isEmpty) {
      _snack('Semua field wajib diisi!', Colors.orange);
      return;
    }
    if (_newCtrl.text.length < 4) {
      _snack('Password baru minimal 4 karakter!', Colors.orange);
      return;
    }

    setState(() => _saving = true);
    final valid = await DBHelper.instance.cekPassword(_oldCtrl.text);

    if (valid) {
      await DBHelper.instance.updatePassword(_newCtrl.text);
      _oldCtrl.clear();
      _newCtrl.clear();
      _snack('Password berhasil diperbarui! ✓', Colors.green);
    } else {
      _snack('Password saat ini salah!', Colors.red);
    }

    if (mounted) setState(() => _saving = false);
  }

  void _snack(String msg, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Pengaturan'),
      backgroundColor: const Color(0xFF6A9CFD),
      foregroundColor: Colors.white,
    ),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Ganti Password ──
          const Text('GANTI PASSWORD',
              style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),

          TextField(
            controller: _oldCtrl,
            obscureText: _obscureOld,
            decoration: InputDecoration(
              labelText: 'PASSWORD SAAT INI',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureOld ? Icons.visibility_off : Icons.visibility,
                ),
                onPressed: () {
                  setState(() => _obscureOld = !_obscureOld);
                },
              ),
            ),
          ),
          const SizedBox(height: 16),

          TextField(
            controller: _newCtrl,
            obscureText: _obscureNew,
            onSubmitted: (_) => _simpanPassword(),
            decoration: InputDecoration(
              labelText: 'PASSWORD BARU',
              prefixIcon: const Icon(Icons.lock_reset),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureNew ? Icons.visibility_off : Icons.visibility,
                ),
                onPressed: () {
                  setState(() => _obscureNew = !_obscureNew);
                },
              ),
            ),
          ),
          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity, height: 50,
            child: FilledButton(
              onPressed: _saving ? null : _simpanPassword,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF6A9CFD),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              child: _saving
                  ? const SizedBox(
                      width: 20, height: 20,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                  : const Text('SIMPAN PASSWORD',
                      style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),

          const SizedBox(height: 40),
          const Divider(),
          const SizedBox(height: 16),

          // ── Info Developer ──
          const Text('DEVELOPER',
              style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: Colors.grey.shade200,
              backgroundImage: const AssetImage(
                'assets/elis.jpg',
              ),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'ELIS NURHIDAYATI',
                  style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  'NIM: 2241720035',
                  style: TextStyle(color: Colors.grey),
                ),
                Text(
                  'DEVELOPER APLIKASI',
                  style: TextStyle(
                      color: Color(0xFF6A9CFD),
                      fontSize: 12,
                      fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ]),
          const SizedBox(height: 30),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: FilledButton(
              onPressed: () {
                Navigator.pushReplacement(context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()));
              },
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFF56A79),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('LOGOUT',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          )
        ],
      ),
    ),
  );
}