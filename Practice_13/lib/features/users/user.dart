import 'address.dart';

class User {
  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.website,
    required this.address,
  });

  final int id;
  final String name;
  final String email;
  final String phone;
  final String website;
  final Address address;
  String get city => address.city;
  String get phoneDigits => phone.replaceAll(RegExp(r'[^0-9+]'), '');

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'] as int,
    name: json['name'] as String? ?? 'Unknown user',
    email: json['email'] as String? ?? '',
    phone: json['phone'] as String? ?? '',
    website: json['website'] as String? ?? '',
    address: Address.fromJson(
      json['address'] as Map<String, dynamic>? ?? const {},
    ),
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'phone': phone,
    'website': website,
    'address': {
      'city': city,
      'geo': {
        'lat': address.geo.lat.toString(),
        'lng': address.geo.lng.toString(),
      },
    },
  };
}
