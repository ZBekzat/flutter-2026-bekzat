import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.prefs,
    required this.initialPath,
  });

  final SharedPreferencesAsync prefs;
  final String? initialPath;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String? _photoPath;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _photoPath = widget.initialPath;
  }

  Future<void> _chooseGallery() => _pick(ImageSource.gallery);

  Future<void> _takePhoto() async {
    final status = await Permission.camera.request();
    if (!mounted) return;
    switch (status) {
      case PermissionStatus.granted:
        await _pick(ImageSource.camera);
      case PermissionStatus.denied:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Camera access is needed to take a photo.'),
          ),
        );
      case PermissionStatus.permanentlyDenied:
        await _showSettingsDialog();
      case PermissionStatus.restricted:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Camera access is restricted on this device.'),
          ),
        );
      case PermissionStatus.limited:
      case PermissionStatus.provisional:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Camera access is not available.')),
        );
    }
  }

  Future<void> _showSettingsDialog() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Camera permission is off'),
        content: const Text(
          'Allow camera access in app settings to take a profile photo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              await openAppSettings();
            },
            child: const Text('Open settings'),
          ),
        ],
      ),
    );
  }

  Future<void> _pick(ImageSource source) async {
    setState(() => _busy = true);
    try {
      final picked = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1024,
        imageQuality: 85,
      );
      if (!mounted || picked == null) return;
      final directory = await getApplicationDocumentsDirectory();
      if (!mounted) return;
      final saved = await File(
        picked.path,
      ).copy('${directory.path}${Platform.pathSeparator}avatar.jpg');
      await widget.prefs.setString('avatarPath', saved.path);
      if (!mounted) return;
      setState(() => _photoPath = saved.path);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('The photo could not be saved.')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final path = _photoPath;
    final file = path == null ? null : File(path);
    final hasPhoto = file != null && file.existsSync();
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 58,
              backgroundImage: hasPhoto ? FileImage(file) : null,
              child: hasPhoto
                  ? null
                  : const Text('B', style: TextStyle(fontSize: 40)),
            ),
            const SizedBox(height: 20),
            if (_busy) const CircularProgressIndicator(),
            OutlinedButton.icon(
              onPressed: _busy ? null : _chooseGallery,
              icon: const Icon(Icons.photo_library),
              label: const Text('Choose photo'),
            ),
            FilledButton.icon(
              onPressed: _busy ? null : _takePhoto,
              icon: const Icon(Icons.camera_alt),
              label: const Text('Take photo'),
            ),
          ],
        ),
      ),
    );
  }
}
