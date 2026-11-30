class Place {
  final String name;    // nama tampilan, mis. "Jakarta"
  final String region;  // mis. "DKI Jakarta"
  final String adm4;    // kode wilayah tingkat IV (kelurahan/desa) untuk BMKG
  final String asset;   // thumbnail lokal (opsional)

  const Place({
    required this.name,
    required this.region,
    required this.adm4,
    this.asset = '',
  });

  Map<String, dynamic> toJson() =>
      {'name': name, 'region': region, 'adm4': adm4, 'asset': asset};

  factory Place.fromJson(Map<String, dynamic> j) => Place(
        name: j['name'] as String,
        region: j['region'] as String,
        adm4: j['adm4'] as String,
        asset: (j['asset'] ?? '') as String,
      );
}
