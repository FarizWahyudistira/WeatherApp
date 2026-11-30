import 'package:flutter/material.dart';
import '../models/place.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class FavoritePage extends StatelessWidget {
  final ValueChanged<int> onNavigate;
  const FavoritePage({super.key, required this.onNavigate});

  Future<void> _confirmClear(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Hapus semua favorit?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Hapus')),
        ],
      ),
    );
    if (ok == true) appState.clearFavorites();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: appState,
        builder: (context, _) {
          final favs = appState.favorites;
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(children: [
              Row(children: [
                const SizedBox(width: 48),
                const Expanded(
                    child: Center(
                        child: Text('Lokasi Favorit',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)))),
                SizedBox(
                  width: 48,
                  child: favs.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () => _confirmClear(context),
                          icon: const Icon(Icons.delete_outline)),
                ),
              ]),
              Expanded(child: favs.isEmpty ? _empty() : _list(favs)),
              _addButton(),
            ]),
          );
        },
      );

  Widget _empty() => const Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.bookmark, size: 90, color: Colors.white),
          SizedBox(height: 16),
          Text('Belum ada lokasi favorit',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Text('Simpan lokasi favoritmu\nuntuk akses lebih cepat!',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.muted)),
        ]),
      );

  Widget _list(List<Place> favs) => ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 12),
        itemCount: favs.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, i) {
          final p = favs[i];
          return Dismissible(
            key: ValueKey(p.adm4),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              decoration: BoxDecoration(
                  color: Colors.red.shade700,
                  borderRadius: BorderRadius.circular(20)),
              child: const Icon(Icons.delete),
            ),
            onDismissed: (_) => appState.toggleFavorite(p),
            child: AppCard(
              padding: const EdgeInsets.all(10),
              onTap: () {
                appState.selectPlace(p);
                onNavigate(1);
              },
              child: Row(children: [
                PlaceThumb(place: p, size: 60),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(p.name,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text(p.region,
                        style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                  ]),
                ),
                FutureBuilder(
                  future: appState.forecastFor(p),
                  builder: (context, snap) {
                    if (snap.connectionState != ConnectionState.done) {
                      return const SizedBox(
                          width: 20, height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2));
                    }
                    if (snap.hasError || snap.data == null) {
                      return const Icon(Icons.error_outline, color: AppColors.muted);
                    }
                    final s = snap.data!.nowSlot;
                    return Row(children: [
                      Icon(weatherIcon(s.desc), color: weatherColor(s.desc)),
                      const SizedBox(width: 6),
                      Text('${s.temp}°C',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ]);
                  },
                ),
                const SizedBox(width: 8),
              ]),
            ),
          );
        },
      );

  Widget _addButton() => SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          style: FilledButton.styleFrom(
              backgroundColor: AppColors.orange,
              padding: const EdgeInsets.symmetric(vertical: 16)),
          onPressed: () => onNavigate(2),
          icon: const Icon(Icons.add),
          label: const Text('Tambah Lokasi'),
        ),
      );
}
