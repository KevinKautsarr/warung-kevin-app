import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../product.dart';

// Membuat database, membuat tabel, serta proses insert, read, update dan delete produk
class DbHelper {
  static final DbHelper _instance = DbHelper._internal();
  static Future<Database>? _database;

  final String tableName = 'tableProduk';

  DbHelper._internal();
  factory DbHelper() => _instance;

  // Database dibuka sekali saja lalu dipakai bersama
  Future<Database> get _db => _database ??= _initDb();

  Future<Database> _initDb() async {
    String databasePath = await getDatabasesPath();
    String path = join(databasePath, 'warung_kevin.db');
    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  // Membuat tabel produk lalu mengisinya dengan menu awal Warung Kevin
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('CREATE TABLE $tableName('
        'id INTEGER PRIMARY KEY AUTOINCREMENT, '
        'nama TEXT NOT NULL, '
        'deskripsi TEXT NOT NULL, '
        'harga INTEGER NOT NULL, '
        'gambar TEXT NOT NULL, '
        'kategori TEXT NOT NULL)');
    for (final produk in produkAwal) {
      await db.insert(tableName, produk.toMap());
    }
  }

  // Read: mengambil semua produk
  Future<List<Product>> getAllProduk() async {
    final db = await _db;
    final result = await db.query(tableName, orderBy: 'id');
    return result.map((map) => Product.fromMap(map)).toList();
  }

  // Insert: menambah produk baru
  Future<int> saveProduk(Product produk) async {
    final db = await _db;
    return await db.insert(tableName, produk.toMap());
  }

  // Update: mengubah produk berdasarkan id
  Future<int> updateProduk(Product produk) async {
    final db = await _db;
    return await db.update(
      tableName,
      produk.toMap(),
      where: 'id = ?',
      whereArgs: [produk.id],
    );
  }

  // Delete: menghapus produk berdasarkan id
  Future<int> deleteProduk(int id) async {
    final db = await _db;
    return await db.delete(tableName, where: 'id = ?', whereArgs: [id]);
  }
}
