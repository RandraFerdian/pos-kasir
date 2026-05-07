import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class AdvancedCharts {
  // 1. DONUT CHART: Distribusi Kategori
  static Widget buildCategoryDonut(
    List<dynamic> kategoriData,
    double rate,
    String symbol,
  ) {
    if (kategoriData.isEmpty) return const Text("Belum ada data kategori.");

    // Mapping warna untuk tiap kategori
    final Map<String, Color> colorMap = {
      'Basic': AppColors.primary,
      'Premium': Colors.orangeAccent,
      'Milk': Colors.purpleAccent,
    };

    double totalSemua = 0;
    for (var k in kategoriData) {
      totalSemua += (k['total'] as num).toDouble();
    }

    return Container(
      height: 220,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.withOpacity(0.15)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 1,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 40,
                sections: kategoriData.map((data) {
                  double total = (data['total'] as num).toDouble();
                  double percentage = (total / totalSemua) * 100;
                  String katName = data['kategori'].toString();
                  return PieChartSectionData(
                    color: colorMap[katName] ?? Colors.grey,
                    value: percentage,
                    title: '${percentage.toInt()}%',
                    radius: 25,
                    titleStyle: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: kategoriData.map((data) {
                String katName = data['kategori'].toString();
                double convertedVal = (data['total'] as num).toDouble() * rate;
                String displayVal = rate == 1.0
                    ? convertedVal.toInt().toString()
                    : convertedVal.toStringAsFixed(1);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: colorMap[katName] ?? Colors.grey,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              katName,
                              style: AppTextStyles.caption.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              "$symbol $displayVal",
                              style: AppTextStyles.caption.copyWith(
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  // 2. BAR CHART: Analisis Jam Sibuk
  static Widget buildPeakHours(List<dynamic> jamData) {
    if (jamData.isEmpty) return const Text("Belum ada data jam sibuk.");

    double maxY = 0;
    for (var j in jamData) {
      if ((j['total_trx'] as num).toDouble() > maxY)
        maxY = (j['total_trx'] as num).toDouble();
    }

    return Container(
      height: 200,
      padding: const EdgeInsets.only(right: 16, left: 8, top: 24, bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.withOpacity(0.15)),
      ),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: maxY * 1.2,
          titlesData: FlTitlesData(
            show: true,
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ), // Sembunyikan angka di kiri agar lebih clean
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  int index = value.toInt();
                  if (index >= 0 && index < jamData.length) {
                    // Tampilkan format jam (misal 14:00)
                    String jam = jamData[index]['jam'].toString().padLeft(
                      2,
                      '0',
                    );
                    return Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        "$jam:00",
                        style: AppTextStyles.caption.copyWith(fontSize: 9),
                      ),
                    );
                  }
                  return const Text('');
                },
              ),
            ),
          ),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                return BarTooltipItem(
                  "${rod.toY.toInt()} Trx",
                  const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                );
              },
            ),
          ),
          barGroups: List.generate(jamData.length, (index) {
            double value = (jamData[index]['total_trx'] as num).toDouble();
            bool isPeak = value == maxY; // Highlight jam paling sibuk

            return BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: value,
                  color: isPeak
                      ? Colors.orangeAccent
                      : AppColors.primary.withOpacity(0.4),
                  width: 14,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}
