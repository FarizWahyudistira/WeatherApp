import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/place.dart';

/// Local storage (SharedPreferences): list lokasi favorit disimpan sebagai
/// List<String> berisi JSON tiap Place.
class FavoriteStore {
  static const _key = 'favorite_places';

  static Future<List<Place>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? [];
    return raw
        .map((s) => Place.fromJson(jsonDecode(s) as Map<String, dynamic>))
        .toList();
  }

  static Future<void> save(List<Place> places) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        _key, places.map((p) => jsonEncode(p.toJson())).toList());
  }
}
