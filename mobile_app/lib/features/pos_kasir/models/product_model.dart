class ProductModel {
  final int id;
  final String nama;
  final int harga;
  final String kategori;
  final String? image;

  ProductModel({
    required this.id,
    required this.nama,
    required this.harga,
    required this.kategori,
    this.image,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id_produk'] ?? json['id'] ?? 0,
      nama: json['nama_es_teh'] ?? json['nama'] ?? 'Tanpa Nama',
      harga: (json['harga'] as num?)?.toInt() ?? 0,
      kategori: json['kategori'] ?? json['category'] ?? 'Umum',
      image: json['gambar_produk'],
    );
  }
}
