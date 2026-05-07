import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../controllers/riwayat_controller.dart';
import '../../models/riwayat_model.dart';

class RiwayatCard extends StatelessWidget {
  final RiwayatModel item;
  final RiwayatController controller;

  const RiwayatCard({super.key, required this.item, required this.controller});

  // Logika Pop-up Struk dipindah ke sini
  void _tampilkanDetailStruk(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return FutureBuilder<List<Map<String, dynamic>>>(
          future: controller.fetchDetailRiwayat(item.idTransaksi),
          builder: (context, snapshot) {
            return Container(
              padding: const EdgeInsets.all(24),
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.7,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 24),
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  Text(
                    "Detail Transaksi",
                    style: AppTextStyles.heading1.copyWith(fontSize: 20),
                  ),
                  Text(
                    "Trx #${item.idTransaksi} • ${item.tanggalWaktu}",
                    style: AppTextStyles.caption,
                  ),
                  const Divider(height: 32),

                  if (snapshot.connectionState == ConnectionState.waiting)
                    const Expanded(
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  if (snapshot.hasError)
                    const Expanded(
                      child: Center(child: Text("Gagal memuat detail.")),
                    ),
                  if (snapshot.hasData)
                    Expanded(
                      child: ListView.builder(
                        itemCount: snapshot.data!.length,
                        itemBuilder: (context, index) {
                          final detail = snapshot.data![index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "${detail['jumlah_qty']}x ${detail['nama_produk']}",
                                  style: AppTextStyles.bodyText,
                                ),
                                Text(
                                  "Rp ${detail['subtotal']}",
                                  style: AppTextStyles.heading2.copyWith(
                                    fontSize: 15,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),

                  const Divider(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Total Belanja",
                        style: AppTextStyles.heading2.copyWith(fontSize: 16),
                      ),
                      Text(
                        "Rp ${item.totalBayar}",
                        style: AppTextStyles.heading2.copyWith(
                          color: AppColors.primary,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Tunai", style: AppTextStyles.caption),
                      Text(
                        "Rp ${item.uangDiterima}",
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Kembalian", style: AppTextStyles.caption),
                      Text(
                        "Rp ${item.kembalian}",
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _tampilkanDetailStruk(context), // Panggil fungsi pop-up
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.receipt_long_rounded,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Trx #${item.idTransaksi}",
                        style: AppTextStyles.heading2.copyWith(fontSize: 16),
                      ),
                      const SizedBox(height: 4),
                      Text(item.tanggalWaktu, style: AppTextStyles.caption),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text("Total", style: AppTextStyles.caption),
                    const SizedBox(height: 2),
                    Text(
                      "Rp ${item.totalBayar}",
                      style: AppTextStyles.heading2.copyWith(
                        color: AppColors.primary,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
