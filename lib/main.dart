import 'package:apkprodukm/ui/produk_page.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: "apkprodukm",
      // Pastikan home mengarah ke ProdukPage
      home: ProdukPage(), 
      debugShowCheckedModeBanner: false,
    );
  }
}