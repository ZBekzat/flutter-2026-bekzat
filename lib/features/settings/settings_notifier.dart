import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsNotifier extends ChangeNotifier {
  SettingsNotifier(this.prefs, {required this.dark, required this.filter});
  final SharedPreferencesAsync prefs;
  bool dark;
  String filter;
  Future<void> setDark(bool value) async {
    dark = value;
    await prefs.setBool('darkMode', value);
    notifyListeners();
  }

  Future<void> setFilter(String value) async {
    filter = value;
    await prefs.setString('defaultFilter', value);
    notifyListeners();
  }
}
