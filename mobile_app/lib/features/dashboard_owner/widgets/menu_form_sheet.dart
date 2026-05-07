import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../pos_kasir/models/product_model.dart';
import '../controllers/kelola_menu_controller.dart';

class MenuFormSheet {
  static void tampilkan(
    BuildContext context,
    KelolaMenuController controller,
    VoidCallback onSukses, {
    ProductModel? produk,
  }) {
    final namaCtrl = TextEditingController(text: produk?.nama ?? "");
    final hargaCtrl = TextEditingController(
      text: produk?.harga.toString() ?? "",
    );
    String kategori = produk?.kategori ?? "Basic";

    final isEdit = produk != null;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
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
                    isEdit ? "Edit Menu Es Teh" : "Tambah Menu Baru",
                    style: AppTextStyles.heading1.copyWith(fontSize: 20),
                  ),
                  const SizedBox(height: 24),

                  TextField(
                    controller: namaCtrl,
                    decoration: const InputDecoration(
                      labelText: "Nama Menu",
                      prefixIcon: Icon(Icons.local_drink),
                    ),
                  ),
                  const SizedBox(height: 16),

                  TextField(
                    controller: hargaCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "Harga (Rp)",
                      prefixIcon: Icon(Icons.payments),
                    ),
                  ),
                  const SizedBox(height: 16),

                  DropdownButtonFormField<String>(
                    value: kategori,
                    decoration: const InputDecoration(
                      labelText: "Kategori",
                      prefixIcon: Icon(Icons.category),
                    ),
                    items: ["Basic", "Premium", "Milk"]
                        .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                        .toList(),
                    onChanged: (val) => setState(() => kategori = val!),
                  ),
                  const SizedBox(height: 32),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (namaCtrl.text.isEmpty || hargaCtrl.text.isEmpty)
                          return;

                        bool sukses = await controller.simpanProduk(
                          idProduk: produk?.id,
                          nama: namaCtrl.text,
                          harga: int.parse(hargaCtrl.text),
                          kategori: kategori,
                        );

                        if (sukses && context.mounted) {
                          Navigator.pop(context);
                          onSukses(); // Refresh data di layar utama
                        }
                      },
                      child: Text(
                        "Simpan Menu",
                        style: AppTextStyles.heading2.copyWith(
                          color: Colors.white,
                        ),
                      ),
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
}
