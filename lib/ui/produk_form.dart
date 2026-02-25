import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'; // Penting untuk kIsWeb
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:apkprodukm/model/produk.dart';

class ProdukForm extends StatefulWidget {
  final Produk? produk;
  const ProdukForm({Key? key, this.produk}) : super(key: key);

  @override
  _ProdukFormState createState() => _ProdukFormState();
}

class _ProdukFormState extends State<ProdukForm> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  final _kodeController = TextEditingController();
  final _namaController = TextEditingController();
  final _hargaController = TextEditingController();

  XFile? _imageFile; // File gambar yang dipilih
  Uint8List? _webImage; // Khusus penampung gambar di Web
  final ImagePicker _picker = ImagePicker();

  // Alamat API
  String get baseUrl => kIsWeb ? 'http://localhost/produkm' : 'http://10.0.2.2/produkm';

  @override
  void initState() {
    super.initState();
    if (widget.produk != null) {
    _kodeController.text = widget.produk!.kodeProduk ?? '';
    _namaController.text = widget.produk!.namaProduk ?? '';
    _hargaController.text = widget.produk!.hargaProduk?.toString() ?? '0';
    }
  }

  Future<void> _pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      if (kIsWeb) {
        var bytes = await pickedFile.readAsBytes();
        setState(() {
          _webImage = bytes;
          _imageFile = pickedFile;
        });
      } else {
        setState(() {
          _imageFile = pickedFile;
        });
      }
    }
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _isLoading = true; });

    try {
      // Tentukan URL (Tambah atau Update)
      String url = widget.produk == null ? '$baseUrl/create.php' : '$baseUrl/update.php';

      // Gunakan MultipartRequest untuk kirim FILE + TEXT
      var request = http.MultipartRequest('POST', Uri.parse(url));

      if (widget.produk != null) {
        request.fields['id'] = widget.produk!.id.toString();
      }
      request.fields['kode_produk'] = _kodeController.text;
      request.fields['nama_produk'] = _namaController.text;
   request.fields['harga'] = _hargaController.text;

      // Lampirkan Gambar jika ada yang dipilih
      if (_imageFile != null) {
        if (kIsWeb) {
          request.files.add(http.MultipartFile.fromBytes('foto', _webImage!, filename: _imageFile!.name));
        } else {
          request.files.add(await http.MultipartFile.fromPath('foto', _imageFile!.path));
        }
      }

      var response = await request.send();
      var responseData = await http.Response.fromStream(response);
      var data = json.decode(responseData.body);

      if (data['status'] == true || data['success'] == true) {
        Navigator.pop(context, 'update');
      } else {
        _showSnackBar("Gagal: ${data['message'] ?? 'Error server'}");
      }
    } catch (e) {
      _showSnackBar("Koneksi Error: $e");
    } finally {
      setState(() { _isLoading = false; });
    }
  }

  void _showSnackBar(String m) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.produk == null ? "Tambah Produk" : "Edit Produk")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(controller: _kodeController, decoration: const InputDecoration(labelText: "Kode Produk")),
              TextFormField(controller: _namaController, decoration: const InputDecoration(labelText: "Nama Produk")),
              TextFormField(controller: _hargaController, decoration: const InputDecoration(labelText: "Harga"), keyboardType: TextInputType.number),
              const SizedBox(height: 20),
              
              // Preview Gambar yang aman untuk Web & Mobile
              _buildPreview(),
              
              TextButton.icon(onPressed: _pickImage, icon: const Icon(Icons.image), label: const Text("Pilih Gambar")),
              const SizedBox(height: 30),
              _isLoading 
                ? const CircularProgressIndicator() 
                : ElevatedButton(onPressed: _simpan, style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)), child: const Text("SIMPAN DATA")),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPreview() {
    if (_imageFile != null) {
      return kIsWeb 
          ? Image.memory(_webImage!, height: 150) 
          : Image.file(File(_imageFile!.path), height: 150);
    }
    if (widget.produk?.foto != null && widget.produk!.foto != "") {
      return Image.network('$baseUrl/uploads/${widget.produk!.foto}', height: 150);
    }
    return const Icon(Icons.image_outlined, size: 100, color: Colors.grey);
  }
}