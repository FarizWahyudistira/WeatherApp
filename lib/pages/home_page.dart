import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/forecast.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class HomePage extends StatelessWidget {
  final ValueChanged<int> onNavigate;
  const HomePage({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: appState,
        builder: (context, _) {
          final f = appState.forecast;
          if (appState.loading && f == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (f == null) {
            return ErrorView(
                message: appState.error ?? 'Data belum tersedia',
                onRetry: appState.loadCurrent);
          }
          return RefreshIndicator(
            onRefresh: appState.loadCurrent,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _header(),
                const SizedBox(height: 20),
                _location(),
                _hero(f.nowSlot),
                const SizedBox(height: 16),
                _stats(f.nowSlot),
                const SizedBox(height: 12),
                _summary(f),
                const SizedBox(height: 20),
                _preview(f),
                const BmkgCredit(),
              ],
            ),
          );
        },
      );

  Widget _header() => Row(children: [
        const Icon(Icons.wb_cloudy, size: 40, color: Colors.amber),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('WeatherApp',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            Text('Cek cuaca, kapan saja!',
                style: TextStyle(fontSize: 12, color: AppColors.muted)),
          ]),
        ),
        IconButton(
            onPressed: appState.loadCurrent, icon: const Icon(Icons.refresh)),
      ]);

  Widget _location() => InkWell(
        onTap: () => onNavigate(2),
        child: Row(children: [
          const Icon(Icons.location_on, color: AppColors.orange),
          const SizedBox(width: 6),
          Text(appState.current.name,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          const Icon(Icons.keyboard_arrow_down),
        ]),
      );

  Widget _hero(Slot now) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${now.temp}°C',
                  style: const TextStyle(fontSize: 72, fontWeight: FontWeight.bold)),
              Text(now.desc,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            ]),
          ),
          Icon(weatherIcon(now.desc), size: 110, color: weatherColor(now.desc)),
        ]),
      );

  Widget _stat(IconData i, String v, String l) => Expanded(
        child: Column(children: [
          Icon(i, color: AppColors.muted),
          const SizedBox(height: 6),
          Text(v, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(l, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
        ]),
      );

  Widget _stats(Slot s) => AppCard(
        child: Row(children: [
          _stat(Icons.water_drop, '${s.humidity}%', 'Kelembapan'),
          _stat(Icons.air, '${s.wind.toStringAsFixed(0)} km/jam', 'Angin'),
          _stat(Icons.cloud, '${s.cloud}%', 'Tutupan Awan'),
        ]),
      );

  Widget _summary(Forecast f) {
    final d = f.dominantDesc(0);
    return AppCard(
      child: Row(children: [
        Icon(weatherIcon(d), size: 36, color: weatherColor(d)),
        const SizedBox(width: 16),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Hari Ini', style: TextStyle(fontWeight: FontWeight.bold)),
            Text('$d sepanjang hari, suhu ${f.minTemp(0)}°–${f.maxTemp(0)}°C.',
                style: const TextStyle(fontSize: 13)),
          ]),
        ),
      ]),
    );
  }

  Widget _preview(Forecast f) => Column(children: [
        Row(children: [
          const Expanded(
              child: Text('Prakiraan 3 Hari',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
          TextButton(
              onPressed: () => onNavigate(1),
              child: const Text('Lihat Semua ›',
                  style: TextStyle(color: AppColors.orange))),
        ]),
        Row(
          children: List.generate(f.days.length, (i) {
            final d = f.dominantDesc(i);
            final label = DateFormat('EEE, d MMM', 'id_ID')
                .format(f.days[i].first.time);
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: i < f.days.length - 1 ? 8 : 0),
                child: AppCard(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
                  child: Column(children: [
                    Text(label, style: const TextStyle(fontSize: 11)),
                    const SizedBox(height: 8),
                    Icon(weatherIcon(d), color: weatherColor(d), size: 30),
                    const SizedBox(height: 8),
                    Text('${f.minTemp(i)}° / ${f.maxTemp(i)}°',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                  ]),
                ),
              ),
            );
          }),
        ),
      ]);
}
