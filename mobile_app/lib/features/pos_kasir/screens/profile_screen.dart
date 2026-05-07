import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../auth/screens/ubah_password_screen.dart';
import '../../auth/screens/login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AuthController _authController = AuthController();
  int _idUser = 0;
  String _nama = "Memuat...";
  String _role = "";

  @override
  void initState() {
    super.initState();
    _loadDataUser();
  }

  Future<void> _loadDataUser() async {
    final data = await _authController.getUserSession();
    setState(() {
      _idUser = data['id_user'];
      _nama = data['nama'];
      _role = data['role'];
    });
  }

  void _prosesLogout(BuildContext context) async {
    // 1. Munculkan loading (opsional tapi bagus untuk UX)
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    // 2. Hapus sesi
    final AuthController authController = AuthController();
    await authController.logout();

    // 3. Pindah ke layar login dan bersihkan semua riwayat halaman
    if (context.mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false, // Ini yang membuat riwayat terhapus
      );
    }
  }

  // HASIL REFAKTOR 1: Komponen Header Akun
  Widget _buildProfileHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 30,
            backgroundColor: AppColors.primary,
            child: Icon(Icons.person, size: 30, color: Colors.white),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_nama, style: AppTextStyles.heading2),
              Text(
                "Role: ${_role.toUpperCase()}",
                style: AppTextStyles.caption,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // HASIL REFAKTOR 2: Komponen Menu Item
  Widget _buildMenuItem(
    String title,
    IconData icon,
    VoidCallback onTap, {
    bool isDestructive = false,
  }) {
    return Column(
      children: [
        ListTile(
          leading: Icon(
            icon,
            color: isDestructive ? AppColors.error : AppColors.primary,
          ),
          title: Text(
            title,
            style: AppTextStyles.bodyText.copyWith(
              color: isDestructive ? AppColors.error : AppColors.textPrimary,
              fontWeight: isDestructive ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          trailing: isDestructive ? null : const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
        if (!isDestructive)
          const Divider(height: 1), // Tampilkan garis jika bukan item terakhir
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Profil & Pengaturan", style: AppTextStyles.heading2),
        backgroundColor: AppColors.cardWhite,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildProfileHeader(),
          const SizedBox(height: 24),

          // Memanggil menu sekarang jadi sangat ringkas!
          _buildMenuItem("Ubah Kata Sandi", Icons.lock, () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => UbahPasswordScreen(idUser: _idUser),
              ),
            );
          }),

          // PERBAIKAN: Menambahkan Icons.logout_rounded sebagai parameter kedua
          _buildMenuItem(
            "Keluar Akun",
            Icons.logout_rounded,
            () => _prosesLogout(context),
            isDestructive: true,
          ),
        ],
      ),
    );
  }
}
