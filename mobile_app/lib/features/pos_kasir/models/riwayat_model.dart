class RiwayatModel {
  final int idTransaksi;
  final String tanggalWaktu;
  final int totalBayar;
  final int uangDiterima;
  final int kembalian;

  RiwayatModel({
    required this.idTransaksi,
    required this.tanggalWaktu,
    required this.totalBayar,
    required this.uangDiterima,
    required this.kembalian,
  });

  factory RiwayatModel.fromJson(Map<String, dynamic> json) {
    return RiwayatModel(
      idTransaksi: json['id_transaksi'] ?? 0,
      tanggalWaktu: json['tanggal_waktu'] ?? '',
      totalBayar: (json['total_bayar'] as num?)?.toInt() ?? 0,
      uangDiterima: (json['uang_diterima'] as num?)?.toInt() ?? 0,
      kembalian: (json['kembalian'] as num?)?.toInt() ?? 0,
    );
  }
}
