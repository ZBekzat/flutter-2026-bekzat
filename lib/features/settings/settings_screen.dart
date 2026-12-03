import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';

import '../auth/auth_notifier.dart';
import 'settings_notifier.dart';
import '../profile/profile_notifier.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsNotifier>();
    final profile = context.watch<ProfileNotifier>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings & profile')),
      body: ListView(
        children: [
          const SizedBox(height: 20),
          Center(
            child: GestureDetector(
              onTap: () => _choosePhoto(context),
              child: CircleAvatar(
                radius: 48,
                backgroundImage: profile.photoPath == null
                    ? null
                    : FileImage(File(profile.photoPath!)),
                child: profile.photoPath == null
                    ? const Icon(Icons.add_a_photo)
                    : null,
              ),
            ),
          ),
          SwitchListTile(
            title: const Text('Dark mode'),
            value: settings.dark,
            onChanged: context.read<SettingsNotifier>().setDark,
          ),
          ListTile(
            title: const Text('Default collection filter'),
            trailing: DropdownButton<String>(
              value: settings.filter,
              items: const [
                'All',
                'Reading',
                'Want to read',
                'Finished',
              ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) {
                if (v != null) context.read<SettingsNotifier>().setFilter(v);
              },
            ),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign out'),
            onTap: () => context.read<AuthNotifier>().signOut(),
          ),
        ],
      ),
    );
  }

  Future<void> _choosePhoto(BuildContext context) async {
    final choice = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (c) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Camera'),
              leading: const Icon(Icons.camera_alt),
              onTap: () => Navigator.pop(c, ImageSource.camera),
            ),
            ListTile(
              title: const Text('Gallery'),
              leading: const Icon(Icons.photo),
              onTap: () => Navigator.pop(c, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (choice == null || !context.mounted) return;
    final permission = choice == ImageSource.camera
        ? Permission.camera
        : Permission.photos;
    final result = await permission.request();
    if (!context.mounted) return;
    if (result.isPermanentlyDenied) {
      final open = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('Permission needed'),
          content: const Text(
            'Allow access in app settings to choose a profile photo.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Open settings'),
            ),
          ],
        ),
      );
      if (!context.mounted) return;
      if (open == true) {
        await openAppSettings();
      }
      return;
    }
    if (!result.isGranted && !result.isLimited) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Photo permission was not granted.')),
      );
      return;
    }
    final picked = await ImagePicker().pickImage(
      source: choice,
      maxWidth: 900,
      imageQuality: 85,
    );
    if (picked != null && context.mounted) {
      final directory = await getApplicationDocumentsDirectory();
      final extension = picked.path.contains('.')
          ? picked.path.split('.').last
          : 'jpg';
      final persistentPath =
          '${directory.path}${Platform.pathSeparator}profile_photo.$extension';
      final saved = await File(picked.path).copy(persistentPath);
      if (context.mounted) {
        await context.read<ProfileNotifier>().setPhoto(saved.path);
      }
    }
  }
}
