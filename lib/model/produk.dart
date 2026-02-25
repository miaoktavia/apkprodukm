class Produk {
  int? id;
  String? kodeProduk;
  String? namaProduk;
  int? hargaProduk;
  String? foto;

  Produk({this.id, this.kodeProduk, this.namaProduk, this.hargaProduk, this.foto});

  factory Produk.fromJson(Map<String, dynamic> obj) {
    // 1. Ambil data harga sebagai string untuk menghindari error tipe data
    // Database decimal(10,2) sering dikirim sebagai String "10000.00" oleh PHP
    String hargaStr = obj['harga']?.toString() ?? "0";
    
    // 2. Parse ke double dulu karena ada angka di belakang koma (.00)
    double hargaDouble = double.tryParse(hargaStr) ?? 0.0;

    return Produk(
      // Pastikan id di-parse dari string ke int dengan aman
      id: int.tryParse(obj['id'].toString()), 
      // Sesuaikan key 'kode', 'nama', 'harga', 'foto' dengan kolom di database
      kodeProduk: obj['kode'], 
      namaProduk: obj['nama'], 
      // Konversi double ke int agar sesuai dengan variabel int? hargaProduk
      hargaProduk: hargaDouble.toInt(), 
      foto: obj['foto'],
    );
  }
}