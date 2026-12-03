import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class DatabaseToko {
  static Future<Database>? _db;

  static Future<Database> get database async {
    return await (_db ??= openDatabase(
      kIsWeb ? 'tokokita.db' : p.join(await getDatabasesPath(), 'tokokita.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE produk ('
          'id INTEGER PRIMARY KEY AUTOINCREMENT,'
          'nama TEXT, '
          'harga INTEGER, '
          'tanggal TEXT)',
        );
      },
    ));
  }

  // tambah data
  static Future<int> tambah(String nama, int harga, String tanggal) async {
    final db = await database;
    return await db.insert('produk', {
      'nama': nama,
      'harga': harga,
      'tanggal': tanggal,
    });
  }

  // baca produk
  static Future<List> baca() async {
    final db = await database;
    return await db.query('produk');
  }

  // hapus produk
  static Future<int> hapus(int id) async {
    final db = await database;
    return await db.delete('produk', where: 'id = ?', whereArgs: [id]);
  }
}
