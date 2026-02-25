import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:apkprodukm/model/produk.dart';
import 'package:apkprodukm/ui/produk_form.dart';

class ProdukDetail extends StatefulWidget {
  final Produk produk;
  const ProdukDetail({Key? key, required this.produk}) : super(key: key);

  @override
  _ProdukDetailState createState() => _ProdukDetailState();
}

class _ProdukDetailState extends State<ProdukDetail> {
  String get baseUrl => kIsWeb ? 'http://localhost/produkm' : 'http://10.0.2.2/produkm';

  // Fungsi untuk menghapus data
  Future<void> _hapusData() async {
    try {
      var response = await http.post(
        Uri.parse('$baseUrl/delete.php'),
        body: {'id': widget.produk.id.toString()},
      );

      var data = json.decode(response.body);
      if (data['status'] == true) {
        Navigator.pop(context, 'update'); // Kembali ke list dan refresh
      } else {
        _showSnackBar("Gagal menghapus: ${data['message']}");
      }
    } catch (e) {
      _showSnackBar("Terjadi kesalahan koneksi");
    }
  }

  void _showSnackBar(String m) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  // Dialog Konfirmasi Hapus
  void _confirmHapus() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Konfirmasi"),
        content: const Text("Apakah yakin ingin menghapus produk ini?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _hapusData();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Hapus"),
          ),
        ],
      ),
    );
  }
@override
  Widget build(BuildContext context) {
    return Scaffold(
      // PERBAIKAN: Ganti app_appBar menjadi appBar
      appBar: AppBar(
        title: const Text("Detail Produk"),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),
            // Tampilan Gambar
            widget.produk.foto != null && widget.produk.foto != ""
                ? Image.network(
                    '$baseUrl/uploads/${widget.produk.foto}',
                    height: 250,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (c, e, s) => const Icon(Icons.broken_image, size: 150),
                  )
                : const Icon(Icons.image_not_supported, size: 150),
            
            ListTile(
              title: const Text("Kode"), 
              subtitle: Text(widget.produk.kodeProduk ?? "-"),
            ),
            ListTile(
              title: const Text("Nama"), 
              subtitle: Text(widget.produk.namaProduk ?? "-"),
            ),
            ListTile(
              title: const Text("Harga"), 
              subtitle: Text("Rp ${widget.produk.hargaProduk}"),
            ),
            
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Tombol Edit
                ElevatedButton.icon(
                  onPressed: () async {
                    var res = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ProdukForm(produk: widget.produk),
                      ),
                    );
                    if (res == 'update') Navigator.pop(context, 'update');
                  },
                  icon: const Icon(Icons.edit),
                  label: const Text("Edit"),
                ),
                // Tombol Hapus
                ElevatedButton.icon(
                  onPressed: _confirmHapus,
                  icon: const Icon(Icons.delete),
                  label: const Text("Hapus"),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}