import 'dart:convert';
import 'package:http/http.dart' as http;

class OwnerController {
  final String baseUrl = 'http://10.0.2.2:8000';

  // Di dalam class OwnerController

  Future<Map<String, dynamic>> fetchSummary() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/owner/summary'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // PASTIKAN KONVERSI KE INT AMAN
        return {
          "pendapatan_hari_ini":
              (data['pendapatan_hari_ini'] as num?)?.toInt() ?? 0,
          "trx_hari_ini": (data['trx_hari_ini'] as num?)?.toInt() ?? 0,
          "pendapatan_kemarin":
              (data['pendapatan_kemarin'] as num?)?.toInt() ?? 0,
          "top_produk": data['top_produk'],
          "transaksi_terbaru": data['transaksi_terbaru'],
          "grafik": data['grafik'],
          "kategori_dist": data['kategori_dist'], 
          "jam_sibuk": data['jam_sibuk'],
        };
      } else {
        throw Exception("Gagal mengambil data dashboard");
      }
    } catch (e) {
      rethrow;
    }
  }
}
