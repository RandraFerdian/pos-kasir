import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart'; // Import package baru
import 'app_colors.dart';

class AppTextStyles {
  // Heading Utama (Selamat Datang, Total Bayar)
  static TextStyle heading1 = GoogleFonts.plusJakartaSans(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
    letterSpacing: -0.5,
  );

  // Sub-Heading (Nama Produk, Nama Kasir)
  static TextStyle heading2 = GoogleFonts.plusJakartaSans(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  // Body Text (Harga, Deskripsi)
  static TextStyle bodyText = GoogleFonts.plusJakartaSans(
    fontSize: 15,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  // Caption (Kategori, Tanggal)
  static TextStyle caption = GoogleFonts.plusJakartaSans(
    fontSize: 13,
    fontWeight: FontWeight.normal,
    color: AppColors.textSecondary,
  );

  // Teks Tombol
  static TextStyle buttonText = GoogleFonts.plusJakartaSans(
    fontSize: 16,
    fontWeight: FontWeight.bold,
    color: Colors.white,
  );
}
