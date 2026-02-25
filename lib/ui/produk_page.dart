import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:apkprodukm/model/produk.dart';
import 'package:apkprodukm/ui/produk_form.dart';
import 'package:apkprodukm/ui/produk_detail.dart';

class ProdukPage extends StatefulWidget {
  const ProdukPage({Key? key}) : super(key: key);
  @override
  _ProdukPageState createState() => _ProdukPageState();
}

class _ProdukPageState extends State<ProdukPage> {
  // Base URL dipisah agar lebih bersih untuk pemanggilan gambar
  String get baseUrl => kIsWeb ? 'http://localhost/produkm' : 'http://10.0.2.2/produkm';

  Future<List<Produk>> getProduk() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/list.php'));
      if (response.statusCode == 200) {
        List jsonResponse = json.decode(response.body);
        return jsonResponse.map((data) => Produk.fromJson(data)).toList();
      } else {
        throw Exception('Gagal muat data: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Kesalahan Koneksi: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Data Produk"),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              // Menunggu hasil dari Form (jika 'update', maka refresh list)
              var res = await Navigator.push(
                context, 
                MaterialPageRoute(builder: (context) => const ProdukForm())
              );
              if (res == 'update') setState(() {});
            },
          )
        ],
      ),
      // RefreshIndicator memungkinkan user swipe ke bawah untuk refresh data
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() {});
        },
        child: FutureBuilder<List<Produk>>(
          future: getProduk(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(child: Text("Terjadi kesalahan: ${snapshot.error}"));
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text("Tidak ada data produk"));
            }

            return ListView.builder(
              itemCount: snapshot.data!.length,
              itemBuilder: (context, i) {
                var p = snapshot.data![i];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  child: ListTile(
                    leading: Container(
                      width: 50,
                      height: 50,
                      color: Colors.grey[200],
                      child: (p.foto != null && p.foto != "")
                          ? Image.network(
                              '$baseUrl/uploads/${p.foto}',
                              fit: BoxFit.cover,
                              errorBuilder: (c, e, s) => const Icon(Icons.broken_image),
                            )
                          : const Icon(Icons.image),
                    ),
                    title: Text(
                      p.namaProduk ?? "Tanpa Nama",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text("Rp ${p.hargaProduk}"),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () async {
                      // Menunggu hasil dari Detail (jika hapus/edit, refresh list)
                      var res = await Navigator.push(
                        context, 
                        MaterialPageRoute(builder: (context) => ProdukDetail(produk: p))
                      );
                      if (res == 'update') setState(() {});
                    },
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}