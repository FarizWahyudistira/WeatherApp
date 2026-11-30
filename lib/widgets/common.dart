import 'package:flutter/material.dart';
import '../models/place.dart';
import '../theme.dart';

IconData weatherIcon(String desc) {
  final d = desc.toLowerCase();
  if (d.contains('petir')) return Icons.thunderstorm;
  if (d.contains('hujan')) return Icons.grain;
  if (d.contains('kabut') || d.contains('asap') || d.contains('kabur')) {
    return Icons.foggy;
  }
  if (d.contains('cerah berawan')) return Icons.wb_cloudy;
  if (d.contains('berawan')) return Icons.cloud;
  return Icons.wb_sunny;
}

Color weatherColor(String desc) {
  final d = desc.toLowerCase();
  if (d.contains('cerah')) return Colors.amber;
  return Colors.white;
}

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  const AppCard(
      {super.key,
      required this.child,
      this.padding = const EdgeInsets.all(16),
      this.onTap});

  @override
  Widget build(BuildContext context) => Material(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      );
}

class PlaceThumb extends StatelessWidget {
  final Place place;
  final double size;
  const PlaceThumb({super.key, required this.place, this.size = 56});

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
            colors: [Color(0xFF6C63FF), Color(0xFF3D2FA0)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight),
      ),
      child: const Icon(Icons.location_city, color: Colors.white70),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: place.asset.isEmpty
          ? fallback
          : Image.asset(place.asset,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => fallback),
    );
  }
}

class ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const ErrorView({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.cloud_off, size: 64, color: AppColors.muted),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: AppColors.orange),
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ]),
        ),
      );
}

class BmkgCredit extends StatelessWidget {
  const BmkgCredit({super.key});
  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: Text('Sumber data: BMKG',
              style: TextStyle(color: AppColors.muted, fontSize: 12)),
        ),
      );
}
