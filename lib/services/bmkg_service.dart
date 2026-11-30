import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/forecast.dart';

class BmkgService {
  static const _base = 'https://api.bmkg.go.id/publik/prakiraan-cuaca';

  static Future<Forecast> fetch(String adm4) async {
    try {
      final res = await http
          .get(Uri.parse('$_base?adm4=$adm4'))
          .timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) {
        throw Exception('Server BMKG error (${res.statusCode})');
      }
      return Forecast.fromJson(
          jsonDecode(res.body) as Map<String, dynamic>);
    } on SocketException {
      throw Exception('Tidak ada koneksi internet');
    } on TimeoutException {
      throw Exception('Koneksi timeout, coba lagi');
    } on http.ClientException {
      // Di Flutter Web, request yang diblok CORS juga masuk ke sini.
      throw Exception(
          'Gagal terhubung ke server BMKG. Cek internet, atau jalankan di Android/Windows (bukan Chrome).');
    } on FormatException {
      throw Exception('Format data dari BMKG tidak sesuai');
    }
  }
}
