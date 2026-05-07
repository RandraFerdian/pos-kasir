import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class AuthController {
  // GANTI IP INI DENGAN IP LAPTOP/WIFI ANDA JIKA RUNNING DI HP FISIK
  // Contoh: 'http://192.168.1.15:8000'
  final String baseUrl =
      'http://10.0.2.2:8000'; // Default untuk emulator Android

  // Fungsi Login
  Future<Map<String, dynamic>> login(String username, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"username": username, "password": password}),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        UserModel user = UserModel.fromJson(responseData['data']);
        await _saveUserSession(user);

        return {
          "success": true,
          "message": "Login Berhasil",
          "role": user.role,
        };
      } else {
        final Map<String, dynamic> errorData = jsonDecode(response.body);
        return {
          "success": false,
          "message": errorData['detail'] ?? "Login Gagal",
        };
      }
    } catch (e) {
      return {
        "success": false,
        "message": "Tidak dapat terhubung ke server. Pastikan server aktif.",
      };
    }
  }

  // Fungsi untuk menyimpan data sesi
  Future<void> _saveUserSession(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', true);
    await prefs.setInt('id_user', user.idUser);
    await prefs.setString('nama', user.nama);
    await prefs.setString('role', user.role);
  }

  // Fungsi untuk Logout
Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear(); 
  }

  // Fungsi untuk mengambil data User yang sedang login
  Future<Map<String, dynamic>> getUserSession() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'id_user': prefs.getInt('id_user') ?? 0,
      'nama': prefs.getString('nama') ?? 'Pengguna',
      'role': prefs.getString('role') ?? 'Unknown',
    };
  }
  // Fungsi untuk Ubah Password
  Future<Map<String, dynamic>> ubahPassword(
    int idUser,
    String oldPass,
    String newPass,
  ) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/auth/ubah-password'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "id_user": idUser,
          "password_lama": oldPass,
          "password_baru": newPass,
        }),
      );

      final Map<String, dynamic> responseData = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return {"success": true, "message": responseData['message']};
      } else {
        return {
          "success": false,
          "message": responseData['detail'] ?? "Gagal mengubah password",
        };
      }
    } catch (e) {
      return {"success": false, "message": "Koneksi server bermasalah"};
    }
  }

}
