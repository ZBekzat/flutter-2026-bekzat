class User {
  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.website,
    required this.city,
  });

  final int id;
  final String name;
  final String email;
  final String phone;
  final String website;
  final String city;

  String get phoneDigits => phone.replaceAll(RegExp(r'[^0-9+]'), '');

  factory User.fromJson(Map<String, dynamic> json) {
    final address = json['address'] as Map<String, dynamic>? ?? const {};
    return User(
      id: json['id'] as int,
      name: json['name'] as String? ?? 'Unknown user',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      website: json['website'] as String? ?? '',
      city: address['city'] as String? ?? 'Unknown',
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'phone': phone,
    'website': website,
    'address': {'city': city},
  };
}

class NoConnectionException implements Exception {
  const NoConnectionException();
}

class UsersResult {
  const UsersResult({required this.items, required this.fromCache});

  final List<User> items;
  final bool fromCache;
}
