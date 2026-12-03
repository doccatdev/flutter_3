import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_common_ffi.dart';

import 'package:asesmen3/dbhelper.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  Future main() async {
    // Initialize FFI
    sqfliteFfiInit();

    databaseFactory = databaseFactoryFfi;
  }

  runApp(
    const MaterialApp(debugShowCheckedModeBanner: false, home: Evaluasi()),
  );
}

class Evaluasi extends StatefulWidget {
  const Evaluasi({super.key});

  @override
  State<Evaluasi> createState() => _EvaluasiState();
}

class _EvaluasiState extends State<Evaluasi> {
  final namaController = TextEditingController();
  final hargaController = TextEditingController();

  String tanggalMasuk = "Belum Diisi";
  List daftarProduk = [];

  @override
  void initState() {
    super.initState();
    tampilkan();
  }

  Future<void> tampilkan() async {
    final data = await DatabaseToko.baca();
    setState(() {
      daftarProduk = data;
    });
  }

  // datepicker
  void pilihTanggal() async {
    DateTime? hasil = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000, 1, 1),
      lastDate: DateTime(2030, 12, 31),
    );

    if (hasil != null) {
      setState(() {
        tanggalMasuk = '${hasil.day}/${hasil.month}/${hasil.year}';
      });
    }
  }

  void simpanProduk() async {
    if (namaController.text.isEmpty ||
        hargaController.text.isEmpty ||
        tanggalMasuk == "Belum Diisi") {
      return;
    }
    await DatabaseToko.tambah(
      namaController.text,
      int.parse(hargaController.text),
      tanggalMasuk,
    );

    namaController.clear();
    hargaController.clear();
    setState(() {
      tanggalMasuk = "Belum Diiisi";
    });

    tampilkan();

    final pesan = ScaffoldMessenger.of(context);
    pesan.clearSnackBars();
    pesan.showSnackBar(
      SnackBar(
        content: Text("Produk Berhasil Disimpan"),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.fixed,
      ),
    );
  }

  void cobaAlert(int id) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text("Konfirmasi Hapus"),
        content: Text("Apakah Anda yakin ingin menghapus produk Ini?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Batal"),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await DatabaseToko.hapus(id);
              tampilkan();
            },
            child: Text("Hapus"),
          ),
        ],
      ),
    );
  }

  void DetailProduk(Map<String, Object?> item) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 10),
            Text(
              "Detail Produk",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            ListTile(
              leading: Icon(Icons.shopping_bag),
              title: Text("${item['nama']}"),
            ),
            ListTile(
              leading: Icon(Icons.attach_money),
              title: Text("${item['harga']}"),
            ),
            ListTile(
              leading: Icon(Icons.calendar_today),
              title: Text("${item['tanggal']}"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text("Tutup"),
            ),
            SizedBox(height: 10),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("TokoKita"),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: namaController,
              decoration: InputDecoration(
                labelText: "Nama Produk",
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 20),
            TextField(
              controller: hargaController,
              decoration: InputDecoration(
                labelText: "Harga Produk",
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 20),
            Row(
              children: [
                ElevatedButton(
                  onPressed: () {
                    pilihTanggal();
                  },
                  child: Text("Pilih Tanggal"),
                ),
                SizedBox(width: 20),
                Text(tanggalMasuk),
              ],
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                simpanProduk();
              },
              child: Text("Simpan Produk"),
            ),
            SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: daftarProduk.length,
                itemBuilder: (context, index) {
                  final item = daftarProduk[index];
                  return Card(
                    child: ListTile(
                      title: Text("${item['item']}"),
                      subtitle: Text(
                        "Rp ${item['harga']} • ${item['tanggal']}",
                      ),
                      onTap: () => DetailProduk(item),
                      trailing: IconButton(
                        icon: Icon(Icons.delete, color: Colors.red),
                        onPressed: () => cobaAlert(item['id'] as int),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
