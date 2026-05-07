import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/riwayat_model.dart';

class RiwayatController {
  final String baseUrl = 'http://10.0.2.2:8000';

  Future<List<RiwayatModel>> fetchRiwayat() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/transaksi/riwayat'));

      if (response.statusCode == 200) {
        List data = jsonDecode(response.body)['data'];
        return data.map((json) => RiwayatModel.fromJson(json)).toList();
      } else {
        throw Exception("Gagal mengambil data");
      }
    } catch (e) {
      rethrow;
    }
  }

  // Fungsi untuk mengambil rincian struk
  Future<List<Map<String, dynamic>>> fetchDetailRiwayat(int idTransaksi) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/transaksi/riwayat/$idTransaksi'),
      );

      if (response.statusCode == 200) {
        List data = jsonDecode(response.body)['data'];
        return List<Map<String, dynamic>>.from(data);
      } else {
        throw Exception("Gagal mengambil detail transaksi");
      }
    } catch (e) {
      rethrow;
    }
  }
}
