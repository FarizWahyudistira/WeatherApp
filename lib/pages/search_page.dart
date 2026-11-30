import 'package:flutter/material.dart';
import '../data/places.dart';
import '../models/place.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class SearchPage extends StatefulWidget {
  final ValueChanged<int> onNavigate;
  const SearchPage({super.key, required this.onNavigate});
  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  String _q = '';

  void _open(Place p) {
    appState.selectPlace(p);
    widget.onNavigate(1); // lompat ke tab Forecast
  }

  @override
  Widget build(BuildContext context) {
    final q = _q.trim().toLowerCase();
    final results = popularPlaces
        .where((p) =>
            q.isEmpty ||
            p.name.toLowerCase().contains(q) ||
            p.region.toLowerCase().contains(q))
        .toList();
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) => ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Center(
              child: Text('Cari Lokasi',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
          const SizedBox(height: 16),
          TextField(
            onChanged: (v) => setState(() => _q = v),
            decoration: InputDecoration(
              hintText: 'Cari kota atau daerah...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: AppColors.card,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 20),
          Row(children: [
            const Icon(Icons.local_fire_department, color: AppColors.orange),
            const SizedBox(width: 8),
            Text(q.isEmpty ? 'Kota Populer' : 'Hasil Pencarian',
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ]),
          const SizedBox(height: 12),
          if (results.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: Text('Lokasi tidak ditemukan')),
            ),
          ...results.map((p) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: AppCard(
                  onTap: () => _open(p),
                  padding: const EdgeInsets.all(10),
                  child: Row(children: [
                    PlaceThumb(place: p, size: 60),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 16)),
                            Text(p.region,
                                style: const TextStyle(
                                    fontSize: 12, color: AppColors.muted)),
                          ]),
                    ),
                    IconButton(
                      onPressed: () => appState.toggleFavorite(p),
                      icon: Icon(
                          appState.isFavorite(p)
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color: appState.isFavorite(p)
                              ? AppColors.orange
                              : Colors.white70),
                    ),
                    const Icon(Icons.chevron_right),
                  ]),
                ),
              )),
        ],
      ),
    );
  }
}
