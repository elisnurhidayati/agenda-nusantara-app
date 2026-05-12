import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/db_helper.dart';
import '../models/tugas.dart';

class TambahTugasScreen extends StatefulWidget {
  final String kategori; // 'penting' | 'biasa'
  const TambahTugasScreen({super.key, required this.kategori});
  @override
  State<TambahTugasScreen> createState() => _TambahTugasScreenState();
}

class _TambahTugasScreenState extends State<TambahTugasScreen> {
  final _formKey   = GlobalKey<FormState>();
  final _judulCtrl = TextEditingController();
  final _deskCtrl  = TextEditingController();
  DateTime _tanggal = DateTime.now();
  bool _saving = false;

  bool get _penting => widget.kategori == 'penting';
  Color get _tema   => _penting ? const Color(0xFFF56A79) : const Color(0xFF01ABA3);

  Future<void> _pilihTanggal() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: ColorScheme.light(primary: _tema),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _tanggal = picked);
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    await DBHelper.instance.insertTugas(Tugas(
      judul: _judulCtrl.text.trim(),
      deskripsi: _deskCtrl.text.trim(),
      tanggalJatuhTempo: DateFormat('yyyy-MM-dd').format(_tanggal),
      kategori: widget.kategori,
    ));

    if (!mounted) return;
    setState(() => _saving = false);

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(
          'Tugas ${_penting ? "penting" : "biasa"} berhasil disimpan!'),
      backgroundColor: _tema,
    ));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(_penting
          ? 'Tambah Tugas Penting' : 'Tambah Tugas Biasa'),
      backgroundColor: _tema,
      foregroundColor: Colors.white,
    ),
    body: Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Badge kategori
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: _tema.withOpacity(0.1),
                border: Border.all(color: _tema),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(widget.kategori.toUpperCase(),
                  style: TextStyle(
                      color: _tema,
                      fontWeight: FontWeight.bold,
                      fontSize: 12)),
            ),
            const SizedBox(height: 20),

            // Date Picker tanggal jatuh tempo
            const Text('TANGGAL JATUH TEMPO',
                style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            InkWell(
              onTap: _pilihTanggal,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(children: [
                  Icon(Icons.calendar_month, color: _tema, size: 20),
                  const SizedBox(width: 10),
                  Text(DateFormat('dd MMM yyyy').format(_tanggal),
                      style: const TextStyle(fontSize: 15)),
                ]),
              ),
            ),
            const SizedBox(height: 20),

            // Field judul
            const Text('JUDUL TUGAS',
                style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _judulCtrl,
              decoration: InputDecoration(
                hintText: _penting
                    ? 'Contoh: Submit laporan'
                    : 'Contoh: Beli buah',
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Judul wajib diisi' : null,
            ),
            const SizedBox(height: 20),

            // Field deskripsi
            const Text('DESKRIPSI',
                style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _deskCtrl,
              maxLines: 4,
              decoration: const InputDecoration(
                  hintText: 'Jelaskan tugas...'),
            ),
            const SizedBox(height: 32),

            // Tombol Simpan
            SizedBox(
              width: double.infinity, height: 50,
              child: FilledButton(
                onPressed: _saving ? null : _simpan,
                style: FilledButton.styleFrom(
                  backgroundColor: _tema,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                child: _saving
                    ? const CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2)
                    : const Text('SIMPAN',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}