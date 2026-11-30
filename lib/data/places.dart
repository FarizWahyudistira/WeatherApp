import '../models/place.dart';

/// Daftar kota populer. Kode adm4 = kode wilayah kelurahan/desa (Kemendagri).
/// Cari kode lain di https://github.com/cahyadsn/wilayah (format xx.xx.xx.xxxx).
///
/// Tambahkan Bandung, Surabaya, Medan, dst. dengan cara yang sama, contoh:
///   Place(name: 'Bandung', region: 'Jawa Barat', adm4: '<KODE ADM4>',
///         asset: 'assets/images/bandung.jpg'),
const popularPlaces = <Place>[
  Place(
      name: 'Bogor',
      region: 'Jawa Barat',
      adm4: '32.71.01.1008',
      asset: 'assets/images/bogor.jpg'),
  Place(
      name: 'Jakarta',
      region: 'DKI Jakarta',
      adm4: '31.71.03.1001',
      asset: 'assets/images/jakarta.jpg'),
  Place(
      name: 'Jakarta Selatan',
      region: 'DKI Jakarta',
      adm4: '31.74.04.1006',
      asset: 'assets/images/jaksel.jpg'),
  Place(
      name: 'Ubud',
      region: 'Bali',
      adm4: '51.04.05.1005',
      asset: 'assets/images/ubud.jpg'),
];
