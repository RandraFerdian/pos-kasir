import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../pos_kasir/models/product_model.dart';

class KelolaMenuController {
  final String baseUrl = 'http://10.0.2.2:8000';

  Future<List<ProductModel>> fetchSemuaProduk() async {
    final response = await http.get(Uri.parse('$baseUrl/product'));
    if (response.statusCode == 200) {
      List data = jsonDecode(response.body)['data'];
      return data.map((json) => ProductModel.fromJson(json)).toList();
    }
    throw Exception("Gagal memuat produk");
  }

  Future<bool> simpanProduk({
    int? idProduk,
    required String nama,
    required int harga,
    required String kategori,
  }) async {
    final url = idProduk == null
        ? '$baseUrl/product/'
        : '$baseUrl/product/$idProduk';
    final request = idProduk == null ? http.post : http.put;

    final response = await request(
      Uri.parse(url),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "nama_es_teh": nama,
        "harga": harga,
        "kategori": kategori,
      }),
    );
    return response.statusCode == 200;
  }

  Future<bool> hapusProduk(int idProduk) async {
    final response = await http.delete(Uri.parse('$baseUrl/product/$idProduk'));
    return response.statusCode == 200;
  }
}
