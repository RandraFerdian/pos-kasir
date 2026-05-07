import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import 'kasir_homepage.dart';
import 'riwayat_transaksi_screen.dart';
import 'profile_screen.dart';

class MainKasirScreen extends StatefulWidget {
  const MainKasirScreen({super.key});

  @override
  State<MainKasirScreen> createState() => _MainKasirScreenState();
}

class _MainKasirScreenState extends State<MainKasirScreen> {
  int _selectedIndex = 0; // Menentukan menu mana yang aktif

  // Daftar halaman yang akan ditampilkan
  final List<Widget> _screens = [
    const KasirHomepage(),
    const RiwayatTransaksiScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex], // Tampilkan layar sesuai index
      // Desain Bottom Navigation Bar
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          backgroundColor: AppColors.cardWhite,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.textSecondary,
          showUnselectedLabels: true,
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.point_of_sale_rounded),
              label: 'Kasir',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long_rounded),
              label: 'Riwayat',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_rounded),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}
