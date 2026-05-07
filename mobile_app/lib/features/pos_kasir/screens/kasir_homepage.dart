import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../controllers/pos_controller.dart';

class KasirHomepage extends StatefulWidget {
  const KasirHomepage({super.key});

  @override
  State<KasirHomepage> createState() => _KasirHomepageState();
}

class _KasirHomepageState extends State<KasirHomepage> {
  // Inisialisasi Controller
  final PosController _posController = PosController();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    try {
      await _posController.fetchAllProduk();
      setState(() => _isLoading = false);
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Gagal memuat menu: $e")));
    }
  }

  void _tampilkanPopUpCheckout() {
    TextEditingController uangBayarController = TextEditingController();
    int uangBayar = 0;
    int total = _posController.totalHarga;
    bool isProses = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        // StatefulBuilder digunakan agar popup bisa update tampilan kembalian secara realtime
        return StatefulBuilder(
          builder: (context, setModalState) {
            int kembalian = uangBayar - total;

            return Padding(
              // Padding bawah ini penting agar inputan tidak tertutup keyboard
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 24,
                right: 24,
                top: 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Detail Pembayaran",
                    style: AppTextStyles.heading1.copyWith(fontSize: 22),
                  ),
                  const SizedBox(height: 16),

                  // Info Total
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Total Tagihan:", style: AppTextStyles.bodyText),
                      Text(
                        "Rp $total",
                        style: AppTextStyles.heading2.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 32),

                  // Input Uang Bayar
                  Text(
                    "Uang Bayar (Rp)",
                    style: AppTextStyles.heading2.copyWith(fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: uangBayarController,
                    keyboardType: TextInputType.number,
                    style: AppTextStyles.heading2,
                    decoration: const InputDecoration(
                      hintText: "Contoh: 50000",
                      prefixIcon: Icon(Icons.money),
                    ),
                    onChanged: (value) {
                      // Update perhitungan kembalian setiap kali angka diketik
                      setModalState(() {
                        uangBayar = int.tryParse(value) ?? 0;
                      });
                    },
                  ),
                  const SizedBox(height: 16),

                  // Tampilan Kembalian (Merah jika kurang, Hijau jika pas/lebih)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Kembalian:", style: AppTextStyles.bodyText),
                      Text(
                        kembalian < 0 ? "Uang Kurang!" : "Rp $kembalian",
                        style: AppTextStyles.heading2.copyWith(
                          color: kembalian < 0
                              ? AppColors.error
                              : AppColors.success,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // Tombol Selesaikan Transaksi
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: (kembalian < 0 || isProses)
                          ? null // Tombol mati jika uang kurang atau sedang loading
                          : () async {
                              setModalState(() => isProses = true);

                              // Panggil API Checkout
                              final hasil = await _posController.prosesCheckout(
                                uangBayar,
                                kembalian,
                              );

                              if (hasil['success']) {
                                Navigator.pop(context); // Tutup Popup
                                setState(
                                  () {},
                                ); // Refresh Layar Utama (kosongkan keranjang)

                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Transaksi Berhasil Disimpan!',
                                    ),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                              } else {
                                setModalState(() => isProses = false);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(hasil['message']),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kembalian < 0
                            ? Colors.grey
                            : AppColors.primary,
                      ),
                      child: isProses
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text("Simpan Transaksi"),
                    ),
                  ),
                  const SizedBox(height: 24),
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
    return Scaffold(
      appBar: AppBar(
        title: Text("Menu Es Teh", style: AppTextStyles.heading2),
        backgroundColor: AppColors.cardWhite,
        elevation: 0,
      ),

      bottomNavigationBar: _posController.keranjang.isNotEmpty
          ? _buildCheckoutBar()
          : null,

      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildProductGrid(),
    );
  }

  Widget _buildProductGrid() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.58,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: _posController.produkList.length,
      itemBuilder: (context, index) {
        final item = _posController.produkList[index];
        final qty = _posController.keranjang[item.id] ?? 0;

        return Container(
          decoration: BoxDecoration(
            color: AppColors.cardWhite,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildImagePlaceholder(),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.nama,
                      style: AppTextStyles.heading2.copyWith(fontSize: 16),
                    ),
                    Text(
                      "Rp ${item.harga}",
                      style: AppTextStyles.bodyText.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              _buildQuantitySelector(item.id, qty),
            ],
          ),
        );
      },
    );
  }

  // Widget kecil untuk Tombol +/-
  Widget _buildQuantitySelector(int id, int qty) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: qty == 0
          ? SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => setState(() => _posController.tambahItem(id)),
                child: const Text("Tambah"),
              ),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: () =>
                      setState(() => _posController.kurangiItem(id)),
                  icon: const Icon(
                    Icons.remove_circle_outline,
                    color: AppColors.primary,
                  ),
                ),
                Text("$qty", style: AppTextStyles.heading2),
                IconButton(
                  onPressed: () =>
                      setState(() => _posController.tambahItem(id)),
                  icon: const Icon(Icons.add_circle, color: AppColors.primary),
                ),
              ],
            ),
    );
  }

  Widget _buildCheckoutBar() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
      ),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${_posController.totalItem} Item",
                  style: AppTextStyles.caption,
                ),
                Text(
                  "Rp ${_posController.totalHarga}",
                  style: AppTextStyles.heading2.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            ElevatedButton(
              onPressed: () {
                _tampilkanPopUpCheckout();
              },
              style: ElevatedButton.styleFrom(
                minimumSize: Size
                    .zero, // Membatalkan aturan lebar tak terbatas dari tema
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 14,
                ),
              ),
              child: const Text("Checkout"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePlaceholder() {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.1),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: const Center(
          child: Icon(Icons.local_drink, size: 50, color: AppColors.primary),
        ),
      ),
    );
  }
}
