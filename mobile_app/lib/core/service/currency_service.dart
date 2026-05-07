import 'dart:convert';
import 'package:http/http.dart' as http;

class CurrencyService {
  // Simbol mata uang untuk UI
  static const Map<String, String> symbols = {
    'IDR': 'Rp',
    'USD': '\$',
    'EUR': '€',
    'JPY': '¥',
  };

  Future<double> getExchangeRate(String targetCurrency) async {
    if (targetCurrency == 'IDR') return 1.0;

    try {
      final url = Uri.parse(
        'https://api.frankfurter.app/latest?from=IDR&to=$targetCurrency',
      );
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return (data['rates'][targetCurrency] as num).toDouble();
      } else {
        throw Exception("Gagal mengambil kurs. Status: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Error API Frankfurter: $e");
    }
  }
}
