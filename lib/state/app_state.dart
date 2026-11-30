import 'package:flutter/foundation.dart';
import '../data/places.dart';
import '../models/forecast.dart';
import '../models/place.dart';
import '../services/bmkg_service.dart';
import '../services/favorite_store.dart';

class AppState extends ChangeNotifier {
  Place current = popularPlaces.first;
  Forecast? forecast;
  bool loading = false;
  String? error;
  List<Place> favorites = [];
  final Map<String, Forecast> _cache = {};

  Future<void> init() async {
    favorites = await FavoriteStore.load();
    loadCurrent(); // sengaja tidak di-await agar app langsung tampil
  }

  Future<void> selectPlace(Place p) {
    current = p;
    return loadCurrent();
  }

  Future<void> loadCurrent() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      forecast = await forecastFor(current, force: true);
    } catch (e) {
      forecast = null;
      error = e.toString().replaceFirst('Exception: ', '');
    }
    loading = false;
    notifyListeners();
  }

  Future<Forecast> forecastFor(Place p, {bool force = false}) async {
    if (!force && _cache.containsKey(p.adm4)) return _cache[p.adm4]!;
    final f = await BmkgService.fetch(p.adm4);
    _cache[p.adm4] = f;
    return f;
  }

  bool isFavorite(Place p) => favorites.any((f) => f.adm4 == p.adm4);

  Future<void> toggleFavorite(Place p) async {
    if (isFavorite(p)) {
      favorites.removeWhere((f) => f.adm4 == p.adm4);
    } else {
      favorites.add(p);
    }
    await FavoriteStore.save(favorites);
    notifyListeners();
  }

  Future<void> clearFavorites() async {
    favorites.clear();
    await FavoriteStore.save(favorites);
    notifyListeners();
  }
}

final appState = AppState();
