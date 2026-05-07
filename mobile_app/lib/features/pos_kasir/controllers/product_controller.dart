import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product_model.dart';

class ProductController {
  final String baseUrl =
      'http://10.0.2.2:8000'; 

  Future<List<ProductModel>> fetchProduk() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/product'));

      if (response.statusCode == 200) {
        List data = jsonDecode(response.body)['data'];
        return data.map((json) => ProductModel.fromJson(json)).toList();
      } else {
        throw Exception("Gagal ambil data");
      }
    } catch (e) {
      rethrow;
    }
  }
}
