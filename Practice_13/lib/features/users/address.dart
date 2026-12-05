import 'geo.dart';

class Address {
  const Address({required this.city, required this.geo});

  final String city;
  final Geo geo;

  factory Address.fromJson(Map<String, dynamic> json) => Address(
    city: json['city'] as String? ?? 'Unknown',
    geo: Geo.fromJson(json['geo'] as Map<String, dynamic>? ?? const {}),
  );
}
