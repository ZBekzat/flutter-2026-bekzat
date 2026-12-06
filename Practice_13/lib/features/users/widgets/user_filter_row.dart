import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../settings/settings_model.dart';

class UserFilterRow extends StatelessWidget {
  const UserFilterRow({super.key, required this.cities});
  final List<String> cities;
  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: DropdownButton<String?>(
        value: cities.contains(settings.city) ? settings.city : null,
        hint: const Text('All cities'),
        isExpanded: true,
        items: [
          const DropdownMenuItem(value: null, child: Text('All cities')),
          ...cities.map(
            (city) => DropdownMenuItem(value: city, child: Text(city)),
          ),
        ],
        onChanged: (city) => settings.setCity(city),
      ),
    );
  }
}
