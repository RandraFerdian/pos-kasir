import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../controllers/auth_controller.dart';

class UbahPasswordScreen extends StatefulWidget {
  final int idUser;
  const UbahPasswordScreen({super.key, required this.idUser});

  @override
  State<UbahPasswordScreen> createState() => _UbahPasswordScreenState();
}

class _UbahPasswordScreenState extends State<UbahPasswordScreen> {
  final AuthController _authController = AuthController();
  final TextEditingController _lamaController = TextEditingController();
  final TextEditingController _baruController = TextEditingController();
  final TextEditingController _konfirmasiController = TextEditingController();

  bool _isLoading = false;

  void _prosesUbahPassword() async {
    // ... (Logika validasi dan pemanggilan API tetap sama persis seperti sebelumnya)
    String passLama = _lamaController.text;
    String passBaru = _baruController.text;
    String passKonfirmasi = _konfirmasiController.text;

    if (passLama.isEmpty || passBaru.isEmpty || passKonfirmasi.isEmpty) {
      _showSnackbar('Semua kolom harus diisi!', AppColors.error);
      return;
    }

    if (passBaru != passKonfirmasi) {
      _showSnackbar('Konfirmasi password tidak cocok!', AppColors.error);
      return;
    }

    setState(() => _isLoading = true);
    final hasil = await _authController.ubahPassword(
      widget.idUser,
      passLama,
      passBaru,
    );
    setState(() => _isLoading = false);

    if (hasil['success'] && context.mounted) {
      _showSnackbar('Password berhasil diubah!', AppColors.success);
      Navigator.pop(context);
    } else if (context.mounted) {
      _showSnackbar(hasil['message'], AppColors.error);
    }
  }

  // Helper untuk Snackbar agar kode tidak kepanjangan
  void _showSnackbar(String message, Color color) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message), backgroundColor: color));
  }

  // HASIL REFAKTOR: Fungsi pembuat Input Field
  Widget _buildPasswordField(
    String label,
    TextEditingController controller,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        obscureText: true,
        decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Ubah Kata Sandi", style: AppTextStyles.heading2),
        backgroundColor: AppColors.cardWhite,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // Pemanggilan UI sekarang jauh lebih rapi dan bisa dibaca sekilas
          _buildPasswordField(
            "Password Lama",
            _lamaController,
            Icons.lock_outline,
          ),
          _buildPasswordField("Password Baru", _baruController, Icons.lock),
          _buildPasswordField(
            "Konfirmasi Password Baru",
            _konfirmasiController,
            Icons.lock,
          ),

          const SizedBox(height: 16),

          ElevatedButton(
            onPressed: _isLoading ? null : _prosesUbahPassword,
            child: _isLoading
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text("Simpan Password"),
          ),
        ],
      ),
    );
  }
}
