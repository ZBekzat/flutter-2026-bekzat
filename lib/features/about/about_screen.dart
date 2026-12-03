import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/env.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('About')),
    body: FutureBuilder<PackageInfo>(
      future: PackageInfo.fromPlatform(),
      builder: (context, snapshot) {
        final info = snapshot.data;
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Icon(Icons.auto_stories, size: 72),
            const Text(
              'Reading Tracker',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24),
            ),
            ListTile(
              title: const Text('Version'),
              subtitle: Text(
                info == null
                    ? 'Loading…'
                    : '${info.version} (${info.buildNumber})',
              ),
            ),
            ListTile(
              title: const Text('Build mode'),
              subtitle: Text(
                kReleaseMode
                    ? 'release'
                    : kProfileMode
                    ? 'profile'
                    : 'debug',
              ),
            ),
            ListTile(
              title: const Text('Environment'),
              subtitle: Text(Env.name),
            ),
            ListTile(
              title: const Text('Catalogue API host'),
              subtitle: Text(Env.apiHost),
            ),
            ListTile(
              title: const Text('Collection API host'),
              subtitle: Text(Env.collectionHost),
            ),
            AboutListTile(
              icon: const Icon(Icons.description),
              applicationName: 'Reading Tracker',
              applicationVersion: info?.version,
              child: const Text('Licences'),
            ),
          ],
        );
      },
    ),
  );
}
