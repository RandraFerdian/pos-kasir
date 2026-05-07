import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../controllers/riwayat_controller.dart';
import '../models/riwayat_model.dart';
import 'widgets/riwayat_card.dart';

class RiwayatTransaksiScreen extends StatefulWidget {
  const RiwayatTransaksiScreen({super.key});

  @override
  State<RiwayatTransaksiScreen> createState() => _RiwayatTransaksiScreenState();
}

class _RiwayatTransaksiScreenState extends State<RiwayatTransaksiScreen> {
  final RiwayatController _riwayatController = RiwayatController();
  late Future<List<RiwayatModel>> _futureRiwayat;

  @override
  void initState() {
    super.initState();
    initializeDateFormatting('id_ID', null);
    _loadRiwayat();
  }

  void _loadRiwayat() {
    _futureRiwayat = _riwayatController.fetchRiwayat();
  }

  String _formatHeaderTanggal(String tanggalWaktu) {
    try {
      String datePart = tanggalWaktu.split(' ')[0];
      DateTime parsedDate = DateFormat("dd-MM-yyyy").parse(datePart);
      return DateFormat("EEEE, d MMMM yyyy", "id_ID").format(parsedDate);
    } catch (e) {
      return tanggalWaktu;
    }
  }

  Widget _buildDateHeader(String tanggal) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 12, left: 4),
      child: Text(
        _formatHeaderTanggal(tanggal),
        style: AppTextStyles.heading2.copyWith(
          fontSize: 14,
          color: AppColors.textSecondary,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Riwayat Transaksi", style: AppTextStyles.heading2),
        backgroundColor: AppColors.cardWhite,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.primary),
            onPressed: _loadRiwayat,
          ),
        ],
      ),
      body: FutureBuilder<List<RiwayatModel>>(
        future: _futureRiwayat,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting)
            return const Center(child: CircularProgressIndicator());

          final riwayatList = snapshot.data ?? [];
          if (riwayatList.isEmpty)
            return const Center(child: Text("Belum ada transaksi."));

          return RefreshIndicator(
            onRefresh: () async => _loadRiwayat(),
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: riwayatList.length,
              itemBuilder: (context, index) {
                final item = riwayatList[index];

                bool showHeader =
                    index == 0 ||
                    (item.tanggalWaktu.split(' ')[0] !=
                        riwayatList[index - 1].tanggalWaktu.split(' ')[0]);

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (showHeader) _buildDateHeader(item.tanggalWaktu),
                    RiwayatCard(item: item, controller: _riwayatController),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }
}
