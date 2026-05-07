import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class DashboardComponents {
  // Fungsi helper untuk memformat angka sesuai mata uang
  static String formatCurrency(dynamic value, double rate, String symbol) {
    double converted = (value as num).toDouble() * rate;
    if (rate == 1.0) {
      return "$symbol ${converted.toInt()}"; // Format IDR tanpa desimal
    } else {
      return "$symbol ${converted.toStringAsFixed(2)}"; // Format Asing dengan 2 desimal
    }
  }

  static Widget buildPendapatanCard(
    dynamic hariIni,
    dynamic kemarin,
    double rate,
    String symbol,
  ) {
    int current = (hariIni as num).toInt();
    int past = (kemarin as num).toInt();
    double tren = past > 0 ? ((current - past) / past) * 100 : 0;
    bool isNaik = tren >= 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.withOpacity(0.15)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Pendapatan Hari Ini",
                style: AppTextStyles.caption.copyWith(fontSize: 14),
              ),
              const Icon(
                Icons.insights,
                color: AppColors.textSecondary,
                size: 20,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            formatCurrency(current, rate, symbol),
            style: AppTextStyles.heading1.copyWith(
              fontSize: 32,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isNaik
                      ? Colors.greenAccent.withOpacity(0.2)
                      : Colors.redAccent.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      isNaik ? Icons.trending_up : Icons.trending_down,
                      color: isNaik ? Colors.green : Colors.red,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      "${tren.abs().toStringAsFixed(1)}%",
                      style: TextStyle(
                        color: isNaik ? Colors.green : Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                "vs Kemarin (${formatCurrency(past, rate, symbol)})",
                style: AppTextStyles.caption.copyWith(fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static Widget buildSecondaryMetrics(
    int trxHariIni,
    int pendapatanHariIni,
    double rate,
    String symbol,
  ) {
    double aovAsli = trxHariIni > 0 ? (pendapatanHariIni / trxHariIni) : 0;

    return Row(
      children: [
        Expanded(
          child: _buildMiniStatCard(
            "Total Transaksi",
            "$trxHariIni",
            "Nota",
            Icons.receipt_long,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildMiniStatCard(
            "Avg. Order Value",
            formatCurrency(aovAsli, rate, symbol),
            "/ Trx",
            Icons.shopping_cart,
          ),
        ),
      ],
    );
  }

  static Widget _buildMiniStatCard(
    String title,
    String value,
    String unit,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.textSecondary, size: 24),
          const SizedBox(height: 12),
          Text(title, style: AppTextStyles.caption.copyWith(fontSize: 12)),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text(
                  value,
                  style: AppTextStyles.heading2.copyWith(fontSize: 18),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 4),
              Text(unit, style: AppTextStyles.caption.copyWith(fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }

  static Widget buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 32, bottom: 16),
      child: Text(title, style: AppTextStyles.heading2.copyWith(fontSize: 18)),
    );
  }

  static Widget buildTopProdukItem(Map<String, dynamic> p, int highestSales) {
    int terjual = (p['terjual'] as num).toInt();
    double ratio = highestSales > 0 ? terjual / highestSales : 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  p['nama'],
                  style: AppTextStyles.bodyText.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                "$terjual Cup",
                style: AppTextStyles.heading2.copyWith(
                  fontSize: 14,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: ratio,
            backgroundColor: AppColors.primary.withOpacity(0.1),
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(4),
            minHeight: 6,
          ),
        ],
      ),
    );
  }
}
