import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/db_helper.dart';
import 'tambah_tugas_screen.dart';
import 'daftar_tugas_screen.dart';
import 'pengaturan_screen.dart';

class BerandaScreen extends StatefulWidget {
  final String username;
  const BerandaScreen({super.key, required this.username});
  @override
  State<BerandaScreen> createState() => _BerandaScreenState();
}

class _BerandaScreenState extends State<BerandaScreen> {
  int _selesai = 0, _belum = 0;
  Map<String, int> _perHari = {};

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final s = await DBHelper.instance.countSelesai();
    final b = await DBHelper.instance.countBelumSelesai();
    final h = await DBHelper.instance.getTugasSelesaiPerHari();
    if (mounted) setState(() { _selesai = s; _belum = b; _perHari = h; });
  }

  String get _labelHariIni {
    final now = DateTime.now();
    const hari = ['Minggu','Senin','Selasa','Rabu','Kamis','Jumat','Sabtu'];
    const bln  = ['','Jan','Feb','Mar','Apr','Mei','Jun',
                   'Jul','Agu','Sep','Okt','Nov','Des'];
    return '${hari[now.weekday % 7]}, ${now.day} ${bln[now.month]} ${now.year}';
  }

  Future<void> _buka(Widget screen) async {
    await Navigator.push(
        context, MaterialPageRoute(builder: (_) => screen));
    _loadData(); // refresh counter setelah kembali
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF8F9FA),
    appBar: AppBar(
      title: const Text('Beranda'),
      backgroundColor: const Color(0xFF6A9CFD),
      foregroundColor: Colors.white,
      automaticallyImplyLeading: false,
    ),
    body: RefreshIndicator(
      onRefresh: _loadData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Halo, ${widget.username}! 👋',
                style: const TextStyle(
                    fontSize: 22, fontWeight: FontWeight.bold)),
            Text(_labelHariIni,
                style: const TextStyle(
                    color: Colors.grey, fontSize: 13)),
            const SizedBox(height: 20),

            // Kartu statistik
            Row(children: [
              Expanded(child: _kartuStat(
                  'TUGAS SELESAI', '$_selesai',
                  const Color(0xFF01ABA3))),
              const SizedBox(width: 12),
              Expanded(child: _kartuStat(
                  'BELUM SELESAI', '$_belum', const Color(0xFFF56A79))),
            ]),
            const SizedBox(height: 16),

            // Grafik bar [BONUS]
            _grafikBar(),
            const SizedBox(height: 20),

            // Grid 4 tombol navigasi
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.25,
              children: [
                _tombolNav(
                    Icons.error_outline,
                    'Tambah Tugas\nPenting',
                    const Color(0xFFF56A79),
                    () => _buka(const TambahTugasScreen(
                        kategori: 'penting'))),
                _tombolNav(
                    Icons.add_task,
                    'Tambah Tugas\nBiasa',
                    const Color(0xFF01ABA3),
                    () => _buka(const TambahTugasScreen(
                        kategori: 'biasa'))),
                _tombolNav(
                    Icons.format_list_bulleted,
                    'Daftar\nTugas',
                    Colors.blue,
                    () => _buka(const DaftarTugasScreen())),
                _tombolNav(
                    Icons.settings_outlined,
                    'Pengaturan',
                    Colors.grey,
                    () => _buka(const PengaturanScreen())),
              ],
            ),
          ],
        ),
      ),
    ),
  );

  Widget _kartuStat(String label, String value, Color color) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.05),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: Colors.grey),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    ),
  );

  Widget _grafikBar() {
    final now = DateTime.now();
    const namaHari = ['Sen','Sel','Rab','Kam','Jum','Sab','Min'];
    // Buat data 7 hari terakhir
    final data = List.generate(7, (i) {
      final d = now.subtract(Duration(days: 6 - i));
      final key = DateFormat('yyyy-MM-dd').format(d);
      final idx = (d.weekday - 1) % 7;
      return MapEntry(namaHari[idx], _perHari[key] ?? 0);
    });
    final maxVal =
        data.map((e) => e.value).fold(0, (a, b) => a > b ? a : b);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('TUGAS SELESAI / HARI',
              style: TextStyle(fontSize: 10, color: Colors.grey)),
          const SizedBox(height: 8),
          SizedBox(
            height: 120,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: data.map((e) {
                final tinggi = maxVal == 0
                    ? 0.0
                    : (e.value / maxVal * 60)
                        .clamp(e.value > 0 ? 8.0 : 0.0, 60.0);
                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (e.value > 0)
                        Text('${e.value}',
                            style: const TextStyle(
                                fontSize: 8, color: Colors.grey)),
                      Container(
                        height: tinggi,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF6A9CFD),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(e.key,
                          style: const TextStyle(
                              fontSize: 9, color: Colors.grey)),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tombolNav(
    IconData icon,
    String label,
    Color color,
    VoidCallback onTap,
  ) =>
    InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
}