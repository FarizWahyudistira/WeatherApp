import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/forecast.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class ForecastPage extends StatefulWidget {
  const ForecastPage({super.key});
  @override
  State<ForecastPage> createState() => _ForecastPageState();
}

class _ForecastPageState extends State<ForecastPage> {
  int _day = 0;
  int _sel = 0;
  static const _tabs = ['Hari Ini', 'Besok', 'Lusa'];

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
          final day = _day.clamp(0, f.days.length - 1);
          final slots = f.days[day];
          final sel = slots[_sel.clamp(0, slots.length - 1)];
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _banner(f),
              const SizedBox(height: 16),
              Row(
                children: List.generate(f.days.length, (i) {
                  final active = i == day;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: SizedBox(
                            width: double.infinity,
                            child: Text(_tabs[i], textAlign: TextAlign.center)),
                        selected: active,
                        selectedColor: AppColors.orange,
                        backgroundColor: AppColors.card,
                        showCheckmark: false,
                        side: BorderSide.none,
                        onSelected: (_) => setState(() {
                          _day = i;
                          _sel = 0;
                        }),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 12),
              ...List.generate(slots.length, (i) => _row(slots[i], i)),
              const SizedBox(height: 8),
              _detail(sel),
              const BmkgCredit(),
            ],
          );
        },
      );

  Widget _banner(Forecast f) => Container(
        height: 120,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
              colors: [Color(0xFF6C63FF), Color(0xFF3D2FA0)]),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              const Icon(Icons.location_on, color: AppColors.orange),
              const SizedBox(width: 6),
              Text(appState.current.name,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            ]),
            Text([f.village, f.city].where((e) => e.isNotEmpty).join(', '),
                style: const TextStyle(fontSize: 12, color: Colors.white70)),
          ],
        ),
      );

  Widget _row(Slot s, int i) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: AppCard(
          onTap: () => setState(() => _sel = i),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(children: [
            SizedBox(
                width: 60,
                child: Text(DateFormat('HH.mm').format(s.time),
                    style: const TextStyle(color: AppColors.muted))),
            Icon(weatherIcon(s.desc), color: weatherColor(s.desc)),
            const SizedBox(width: 12),
            Expanded(
                child: Text(s.desc,
                    style: const TextStyle(fontSize: 12, color: AppColors.muted))),
            Text('${s.temp}°C',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const Icon(Icons.chevron_right),
          ]),
        ),
      );

  Widget _detail(Slot s) => AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Detail Cuaca · ${DateFormat('HH.mm').format(s.time)}',
              style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(children: [
            _item(Icons.thermostat, 'Suhu', '${s.temp}°C'),
            _item(Icons.water_drop, 'Kelembapan', '${s.humidity}%'),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            _item(Icons.air, 'Angin', '${s.wind.toStringAsFixed(0)} km/jam'),
            _item(Icons.cloud, 'Tutupan Awan', '${s.cloud}%'),
          ]),
        ]),
      );

  Widget _item(IconData i, String l, String v) => Expanded(
        child: Row(children: [
          Icon(i, color: AppColors.muted),
          const SizedBox(width: 8),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
            Text(v, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ]),
        ]),
      );
}
