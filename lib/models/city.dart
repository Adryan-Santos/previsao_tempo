// ===================== MODEL =====================
class City {
  final String name;
  final String? state;
  final String country;
  final double latitude;
  final double longitude;

  const City({
    required this.name,
    required this.state,
    required this.country,
    required this.latitude,
    required this.longitude,
  });

  factory City.fromJson(Map<String, dynamic> json) {
    return City(
      name: json['name'] as String,
      state: json['admin1'] as String?,
      country: (json['country'] as String?) ?? '',
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
    );
  }

  String get subtitle => [
        ?state,
        if (country.isNotEmpty) country,
      ].join(', ');
}
