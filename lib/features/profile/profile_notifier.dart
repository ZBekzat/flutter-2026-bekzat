import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileNotifier extends ChangeNotifier {
  ProfileNotifier(this.preferences, {this.photoPath});
  final SharedPreferencesAsync preferences;
  String? photoPath;

  Future<void> setPhoto(String? path) async {
    photoPath = path;
    if (path == null) {
      await preferences.remove('profilePhoto');
    } else {
      await preferences.setString('profilePhoto', path);
    }
    notifyListeners();
  }
}
