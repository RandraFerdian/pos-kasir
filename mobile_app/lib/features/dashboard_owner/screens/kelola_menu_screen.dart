import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../pos_kasir/models/product_model.dart';
import '../controllers/kelola_menu_controller.dart';
import '../widgets/menu_item_card.dart';
import '../widgets/menu_form_sheet.dart';

class KelolaMenuScreen extends StatefulWidget {
  const KelolaMenuScreen({super.key});

  @override
  State<KelolaMenuScreen> createState() => _KelolaMenuScreenState();
}

class _KelolaMenuScreenState extends State<KelolaMenuScreen> {
  final KelolaMenuController _controller = KelolaMenuController();
  late Future<List<ProductModel>> _futureProduk;

  @override
  void initState() {
    super.initState();
    _futureProduk = _controller.fetchSemuaProduk();
  }

  void _loadProduk() {
    setState(() {
      _futureProduk = _controller.fetchSemuaProduk();
    });
  }

  void _konfirmasiHapus(int idProduk, String nama) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Hapus Menu?"),
        content: Text("Yakin ingin menghapus $nama secara permanen?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(context);
              await _controller.hapusProduk(idProduk);
              _loadProduk(); // Refresh list
            },
            child: const Text("Hapus"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text("Kelola Menu", style: AppTextStyles.heading2),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: () async => _loadProduk(),
        child: FutureBuilder<List<ProductModel>>(
          future: _futureProduk,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting)
              return const Center(child: CircularProgressIndicator());
            if (snapshot.hasError)
              return const Center(child: Text("Gagal memuat produk."));

            final listProduk = snapshot.data ?? [];
            if (listProduk.isEmpty)
              return const Center(child: Text("Katalog menu kosong."));

            return ListView.builder(
              padding: const EdgeInsets.all(24),
              itemCount: listProduk.length,
              itemBuilder: (context, index) {
                final produk = listProduk[index];
                return MenuItemCard(
                  produk: produk,
                  onEdit: () => MenuFormSheet.tampilkan(
                    context,
                    _controller,
                    _loadProduk,
                    produk: produk,
                  ),
                  onDelete: () => _konfirmasiHapus(produk.id, produk.nama),
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () =>
            MenuFormSheet.tampilkan(context, _controller, _loadProduk),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          "Tambah Menu",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
