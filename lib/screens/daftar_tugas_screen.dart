import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/db_helper.dart';
import '../models/tugas.dart';

class DaftarTugasScreen extends StatefulWidget {
  const DaftarTugasScreen({super.key});

  @override
  State<DaftarTugasScreen> createState() => _DaftarTugasScreenState();
}

class _DaftarTugasScreenState extends State<DaftarTugasScreen> {
  List<Tugas> _list = [];
  int? _expandedIndex;

  @override
  void initState() {
    super.initState();
    _loadTugas();
  }

  Future<void> _loadTugas() async {
    final data = await DBHelper.instance.getAllTugas();

    data.sort((a, b) {

      // tugas belum selesai di atas
      if (a.selesai != b.selesai) {
        return a.selesai.compareTo(b.selesai);
      }

      // ascending tanggal terdekat
      final tanggalA = DateTime.parse(a.tanggalJatuhTempo);
      final tanggalB = DateTime.parse(b.tanggalJatuhTempo);

      return tanggalA.compareTo(tanggalB);
    });

    if (mounted) {
      setState(() => _list = data);
    }
  }

  Future<void> _toggleSelesai(Tugas t) async {
    final statusBaru = t.selesai == 0 ? 1 : 0;
    final tglSelesai = statusBaru == 1
        ? DateFormat('yyyy-MM-dd').format(DateTime.now())
        : null;

    await DBHelper.instance.toggleSelesai(t.id!, statusBaru, tglSelesai);
    _loadTugas();
  }

  void _toggleExpand(int index) {
    setState(() {
      _expandedIndex = (_expandedIndex == index) ? null : index;
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Daftar Tugas'),
          backgroundColor: const Color(0xFF6A9CFD),
          foregroundColor: Colors.white,
        ),
        body: _list.isEmpty
            ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.inbox_outlined, size: 64, color: Colors.grey),
                    SizedBox(height: 12),
                    Text('Belum ada tugas.',
                        style: TextStyle(color: Colors.grey)),
                    Text('Tambah tugas dari Beranda.',
                        style: TextStyle(color: Colors.grey, fontSize: 12)),
                  ],
                ),
              )
            : RefreshIndicator(
                onRefresh: _loadTugas,
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: _list.length,
                  itemBuilder: (_, i) {
                    final t = _list[i];
                    final penting = t.kategori == 'penting';
                    final selesai = t.selesai == 1;
                    final warna = penting
                        ? const Color(0xFFF56A79)
                        : const Color(0xFF01ABA3);
                    final tglLabel = DateFormat('dd MMM yyyy').format(
                      DateTime.parse(t.tanggalJatuhTempo),
                    );
                    final expanded = _expandedIndex == i;

                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      elevation: 1,
                      child: Column(
                        children: [
                          InkWell(
                            onTap: () => _toggleExpand(i),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 8,
                              ),
                              child: Row(
                                children: [
                                  Checkbox(
                                    value: selesai,
                                    activeColor: warna,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    onChanged: (_) => _toggleSelesai(t),
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          t.judul,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w500,
                                            decoration: selesai
                                                ? TextDecoration.lineThrough
                                                : null,
                                            color: selesai
                                                ? Colors.grey
                                                : null,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          '$tglLabel · ${penting ? "Penting" : "Biasa"}',
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: warna.withValues(alpha: 0.12),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      expanded
                                          ? Icons.arrow_drop_up
                                          : Icons.arrow_drop_down,
                                      color: warna,
                                      size: 28,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          AnimatedCrossFade(
                            firstChild: const SizedBox.shrink(),
                            secondChild: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                              alignment: Alignment.centerLeft,
                              child: Text(
                                t.deskripsi.isEmpty
                                    ? 'Tidak ada deskripsi.'
                                    : t.deskripsi,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                            crossFadeState: expanded
                                ? CrossFadeState.showSecond
                                : CrossFadeState.showFirst,
                            duration: const Duration(milliseconds: 200),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
      );
}