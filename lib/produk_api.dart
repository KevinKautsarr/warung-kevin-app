import 'dart:convert';
import 'package:http/http.dart' as http;
import 'product.dart';

// Membaca data produk dari MySQL lewat REST API PHP
class ProdukApi {
  // Jika dijalankan di HP, ganti localhost dengan IP address komputer, contoh:
  // flutter run --dart-define=API_URL=http://192.168.1.10/warung_kevin/api
  static const String baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://localhost/warung_kevin/api',
  );

  static http.Client client = http.Client();

  static Future<List<Product>> getAllProduk() async {
    final response = await client
        .get(Uri.parse('$baseUrl/produk.php'))
        .timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) {
      throw Exception('Data produk gagal dibaca');
    }
    final List data = jsonDecode(response.body);
    return data.map((json) => Product.fromJson(json)).toList();
  }
}
