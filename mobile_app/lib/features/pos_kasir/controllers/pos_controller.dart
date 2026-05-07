import '../models/product_model.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class PosController {
  final String baseUrl = 'http://10.0.2.2:8000';

  // State Data
  List<ProductModel> produkList = [];
  final Map<int, int> keranjang = {};

  // 1. Fungsi Ambil Data Produk dari API
  Future<void> fetchAllProduk() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/product'));
      if (response.statusCode == 200) {
        List data = jsonDecode(response.body)['data'];
        produkList = data.map((json) => ProductModel.fromJson(json)).toList();
      }
    } catch (e) {
      rethrow;
    }
  }

  // 2. Logika Tambah & Kurang Item
  void tambahItem(int id) {
    keranjang[id] = (keranjang[id] ?? 0) + 1;
  }

  void kurangiItem(int id) {
    if (keranjang.containsKey(id) && keranjang[id]! > 0) {
      keranjang[id] = keranjang[id]! - 1;
      if (keranjang[id] == 0) keranjang.remove(id);
    }
  }

  // 3. Logika Kalkulasi
  int get totalHarga {
    int total = 0;
    keranjang.forEach((id, qty) {
      final produk = produkList.firstWhere((p) => p.id == id);
      total += produk.harga * qty;
    });
    return total;
  }

  int get totalItem {
    int count = 0;
    keranjang.values.forEach((qty) => count += qty);
    return count;
  }

  // Fungsi -- Checkout ---
  Future<Map<String, dynamic>> prosesCheckout(
    int uangBayar,
    int kembalian,
  ) async {
    List<Map<String, dynamic>> items = [];
    keranjang.forEach((id, qty) {
      final produk = produkList.firstWhere((p) => p.id == id);
      items.add({"id_produk": id, "jumlah": qty, "harga_satuan": produk.harga});
    });

    final bodyData = {
      "total_bayar": totalHarga,
      "uang_diterima": uangBayar,
      "kembalian": kembalian,
      "items": items,
    };

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/transaksi/checkout'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(bodyData),
      );

      if (response.statusCode == 200) {
        keranjang.clear();
        return {"success": true};
      } else {
        return {"success": false, "message": "Gagal terhubung ke database"};
      }
    } catch (e) {
      return {"success": false, "message": "Terjadi kesalahan koneksi"};
    }
  }
}
