import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../auth/controllers/auth_controller.dart';
import '../controllers/owner_controller.dart';
import '../../../core/service/currency_service.dart';
import '../widgets/dashboard_components.dart';
import '../widgets/sales_chart.dart';
import '../widgets/advanced_charts.dart';

class OwnerHomeScreen extends StatefulWidget {
  const OwnerHomeScreen({super.key});

  @override
  State<OwnerHomeScreen> createState() => _OwnerHomeScreenState();
}

class _OwnerHomeScreenState extends State<OwnerHomeScreen> {
  final OwnerController _controller = OwnerController();
  final AuthController _authController = AuthController();
  final CurrencyService _currencyService = CurrencyService();

  late Future<Map<String, dynamic>> _summaryFuture;
  String _namaOwner = "Owner";

  // State untuk Mata Uang
  String _selectedCurrency = 'IDR';
  double _currentRate = 1.0;
  bool _isLoadingCurrency = false;

  final List<String> _availableCurrencies = ['IDR', 'USD', 'EUR', 'JPY'];

  @override
  void initState() {
    super.initState();
    _summaryFuture = _controller.fetchSummary();
    _loadData();
  }

  void _loadData() async {
    final session = await _authController.getUserSession();
    if (mounted) {
      setState(() {
        _namaOwner = session['nama'] ?? 'Owner';
        _summaryFuture = _controller.fetchSummary();
      });
    }
  }

  // Fungsi untuk mengganti kurs melalui API Frankfurter
  void _changeCurrency(String newCurrency) async {
    if (newCurrency == _selectedCurrency) return;

    setState(() => _isLoadingCurrency = true);

    try {
      double rate = await _currencyService.getExchangeRate(newCurrency);
      if (mounted) {
        setState(() {
          _selectedCurrency = newCurrency;
          _currentRate = rate;
          _isLoadingCurrency = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingCurrency = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Gagal mengonversi mata uang: $e")),
        );
      }
    }
  }

  // Komponen Tombol Pemilih Mata Uang (Chips)
  Widget _buildCurrencySelector() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _availableCurrencies.map((currency) {
          bool isSelected = currency == _selectedCurrency;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(
                currency,
                style: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textSecondary,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              selected: isSelected,
              selectedColor: AppColors.primary,
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: isSelected
                      ? AppColors.primary
                      : Colors.grey.withOpacity(0.2),
                ),
              ),
              onSelected: (_) => _changeCurrency(currency),
            ),
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String symbol = CurrencyService.symbols[_selectedCurrency] ?? '';

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => _loadData(),
          child: FutureBuilder<Map<String, dynamic>>(
            future: _summaryFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting)
                return const Center(child: CircularProgressIndicator());
              if (snapshot.hasError)
                return Center(
                  child: Text("Gagal memuat data. Error: ${snapshot.error}"),
                );

              final data = snapshot.data!;
              final topProduk = data['top_produk'] as List;
              int highestSales = topProduk.isNotEmpty
                  ? (topProduk[0]['terjual'] as num).toInt()
                  : 0;

              return Stack(
                children: [
                  ListView(
                    padding: const EdgeInsets.all(24),
                    children: [
                      // HEADER
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Overview Bisnis",
                                style: AppTextStyles.heading1.copyWith(
                                  fontSize: 24,
                                ),
                              ),
                              Text(
                                "Data historis & performa hari ini",
                                style: AppTextStyles.caption,
                              ),
                            ],
                          ),
                          const CircleAvatar(
                            radius: 20,
                            backgroundColor: AppColors.primary,
                            child: Icon(
                              Icons.analytics_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      // CURRENCY SWAPPER
                      Row(
                        children: [
                          const Icon(
                            Icons.currency_exchange,
                            size: 16,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 8),
                          Expanded(child: _buildCurrencySelector()),
                        ],
                      ),
                      const SizedBox(height: 24),
                      // KARTU PENDAPATAN
                      DashboardComponents.buildPendapatanCard(
                        data['pendapatan_hari_ini'],
                        data['pendapatan_kemarin'],
                        _currentRate,
                        symbol,
                      ),
                      const SizedBox(height: 16),
                      // KARTU METRIK SEKUNDER
                      DashboardComponents.buildSecondaryMetrics(
                        data['trx_hari_ini'],
                        data['pendapatan_hari_ini'],
                        _currentRate,
                        symbol,
                      ),
                      // GRAFIK ANALITIK 7 HARI (TREN OMZET)
                      DashboardComponents.buildSectionTitle(
                        "Tren Omzet (7 Hari)",
                      ),
                      SalesChart(
                        grafikData: data['grafik'] ?? [],
                        exchangeRate: _currentRate,
                        currencySymbol: symbol,
                      ),
                      // DONUT CHART: DISTRIBUSI KATEGORI
                      DashboardComponents.buildSectionTitle(
                        "Distribusi Kategori",
                      ),
                      AdvancedCharts.buildCategoryDonut(
                        data['kategori_dist'] ?? [],
                        _currentRate,
                        symbol,
                      ),
                      // BAR CHART: JAM SIBUK
                      DashboardComponents.buildSectionTitle(
                        "Analisis Jam Sibuk",
                      ),
                      AdvancedCharts.buildPeakHours(data['jam_sibuk'] ?? []),
                      // TOP PRODUK (Tetap ada di paling bawah)
                      DashboardComponents.buildSectionTitle(
                        "Kontribusi Produk",
                      ),
                      if (topProduk.isEmpty)
                        const Text("Belum ada data penjualan.")
                      else
                        ...topProduk.map(
                          (p) => DashboardComponents.buildTopProdukItem(
                            p,
                            highestSales,
                          ),
                        ),

                      const SizedBox(height: 32),
                    ],
                  ),

                  // LOADING OVERLAY SAAT KONVERSI MATA UANG
                  if (_isLoadingCurrency)
                    Container(
                      color: Colors.white.withOpacity(0.7),
                      child: const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
