/// Satu data prakiraan (per 3 jam) dari BMKG.
class Slot {
  final DateTime time;
  final int temp, humidity, cloud;
  final double wind;
  final String desc;

  Slot({
    required this.time,
    required this.temp,
    required this.humidity,
    required this.cloud,
    required this.wind,
    required this.desc,
  });

  factory Slot.fromJson(Map<String, dynamic> j) => Slot(
        time: DateTime.parse(
            (j['local_datetime'] as String).replaceFirst(' ', 'T')),
        temp: (j['t'] as num).round(),
        humidity: (j['hu'] as num).round(),
        cloud: (j['tcc'] as num).round(),
        wind: (j['ws'] as num).toDouble(),
        desc: (j['weather_desc'] ?? '-') as String,
      );
}

class Forecast {
  final String village, city, province;
  final List<List<Slot>> days; // 3 hari x 8 slot

  Forecast({
    required this.village,
    required this.city,
    required this.province,
    required this.days,
  });

  factory Forecast.fromJson(Map<String, dynamic> json) {
    final lokasi = (json['lokasi'] as Map<String, dynamic>?) ?? {};
    final data = json['data'] as List;
    if (data.isEmpty) throw const FormatException('Data prakiraan kosong');
    final cuaca = (data[0] as Map<String, dynamic>)['cuaca'] as List;
    final days = cuaca
        .map((d) => (d as List)
            .map((s) => Slot.fromJson(s as Map<String, dynamic>))
            .toList())
        .toList();
    return Forecast(
      village: (lokasi['desa'] ?? '') as String,
      city: (lokasi['kotkab'] ?? '') as String,
      province: (lokasi['provinsi'] ?? '') as String,
      days: days,
    );
  }

  /// Slot yang waktunya paling dekat dengan sekarang.
  Slot get nowSlot {
    final now = DateTime.now();
    return days
        .expand((d) => d)
        .reduce((a, b) => a.time.difference(now).abs() <
                b.time.difference(now).abs()
            ? a
            : b);
  }

  int minTemp(int d) =>
      days[d].map((s) => s.temp).reduce((a, b) => a < b ? a : b);
  int maxTemp(int d) =>
      days[d].map((s) => s.temp).reduce((a, b) => a > b ? a : b);

  /// Kondisi yang paling sering muncul pada hari ke-d.
  String dominantDesc(int d) {
    final count = <String, int>{};
    for (final s in days[d]) {
      count[s.desc] = (count[s.desc] ?? 0) + 1;
    }
    return count.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  }
}
