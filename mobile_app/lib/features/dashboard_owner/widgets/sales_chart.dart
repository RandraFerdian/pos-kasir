import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class SalesChart extends StatelessWidget {
  final List<dynamic> grafikData;
  final double exchangeRate;
  final String currencySymbol;

  const SalesChart({
    super.key,
    required this.grafikData,
    this.exchangeRate = 1.0,
    this.currencySymbol = 'Rp',
  });

  @override
  Widget build(BuildContext context) {
    if (grafikData.isEmpty)
      return const Center(child: Text("Belum ada data grafik."));

    double maxY = 0;
    List<FlSpot> spots = [];

    for (int i = 0; i < grafikData.length; i++) {
      // Konversi nilai grafik sesuai rate
      double totalAsli = (grafikData[i]['total'] as num).toDouble();
      double convertedTotal = totalAsli * exchangeRate;

      if (convertedTotal > maxY) maxY = convertedTotal;
      spots.add(FlSpot(i.toDouble(), convertedTotal));
    }

    // Menyesuaikan pembagi sumbu Y agar tidak terlalu rapat saat jadi USD/EUR
    double yDivider = exchangeRate == 1.0 ? 1000 : 1;
    String ySuffix = exchangeRate == 1.0 ? 'k' : '';

    return Container(
      height: 280,
      padding: const EdgeInsets.only(right: 24, left: 8, top: 24, bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.withOpacity(0.15)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10),
        ],
      ),
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: maxY == 0 ? 1 : maxY / 4,
            getDrawingHorizontalLine: (value) => FlLine(
              color: Colors.grey.withOpacity(0.2),
              strokeWidth: 1,
              dashArray: [5, 5],
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 30,
                interval: 1,
                getTitlesWidget: (value, meta) {
                  int index = value.toInt();
                  if (index >= 0 && index < grafikData.length) {
                    String hari = grafikData[index]['hari'].toString().split(
                      ' ',
                    )[0];
                    return Padding(
                      padding: const EdgeInsets.only(top: 10.0),
                      child: Text(
                        hari,
                        style: AppTextStyles.caption.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  }
                  return const Text('');
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 45,
                getTitlesWidget: (value, meta) {
                  if (value == 0) return const Text('');
                  String formattedValue = exchangeRate == 1.0
                      ? (value / yDivider).toInt().toString()
                      : (value / yDivider).toStringAsFixed(1);
                  return Text(
                    "$currencySymbol$formattedValue$ySuffix",
                    style: AppTextStyles.caption.copyWith(fontSize: 11),
                  );
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          minX: 0,
          maxX: (grafikData.length - 1).toDouble(),
          minY: 0,
          maxY: maxY * 1.2,
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: AppColors.primary,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, barData, index) =>
                    FlDotCirclePainter(
                      radius: 4,
                      color: Colors.white,
                      strokeWidth: 2,
                      strokeColor: AppColors.primary,
                    ),
              ),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary.withOpacity(0.3),
                    AppColors.primary.withOpacity(0.0),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ],
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipItems: (touchedSpots) {
                return touchedSpots.map((LineBarSpot touchedSpot) {
                  String val = exchangeRate == 1.0
                      ? touchedSpot.y.toInt().toString()
                      : touchedSpot.y.toStringAsFixed(2);
                  return LineTooltipItem(
                    "$currencySymbol $val",
                    const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                }).toList();
              },
            ),
          ),
        ),
      ),
    );
  }
}
