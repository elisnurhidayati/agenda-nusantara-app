class Tugas {
  int? id;
  String judul;
  String deskripsi;
  String tanggalJatuhTempo;
  String kategori;  // 'penting' | 'biasa'
  int selesai;      // 0 = belum selesai, 1 = sudah selesai
  String? tanggalSelesai;

  Tugas({
    this.id,
    required this.judul,
    required this.deskripsi,
    required this.tanggalJatuhTempo,
    required this.kategori,
    this.selesai = 0,
    this.tanggalSelesai,
  });

  // Konversi objek Tugas ke Map untuk penyimpanan di database (INSERT/UPDATE)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'judul': judul,
      'deskripsi': deskripsi,
      'tanggal_jatuh_tempo': tanggalJatuhTempo,
      'kategori': kategori,
      'selesai': selesai,
      'tanggal_selesai': tanggalSelesai,
    };
  }

  // Konversi Map dari database ke objek Tugas (SELECT)
  factory Tugas.fromMap(Map<String, dynamic> map) {
    return Tugas(
      id: map['id'],
      judul: map['judul'],
      deskripsi: map['deskripsi'],
      tanggalJatuhTempo: map['tanggal_jatuh_tempo'],
      kategori: map['kategori'],
      selesai: map['selesai'],
      tanggalSelesai: map['tanggal_selesai'],
    );
  }
}