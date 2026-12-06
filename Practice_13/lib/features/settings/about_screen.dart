import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_client.dart';
import '../../core/env.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  String get _buildMode => kReleaseMode
      ? 'release'
      : kProfileMode
      ? 'profile'
      : 'debug';

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('About')),
    body: FutureBuilder<PackageInfo>(
      future: PackageInfo.fromPlatform(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final info = snapshot.data!;
        final host = context.watch<ApiClient>().host;
        return ListView(
          children: [
            ListTile(
              title: const Text('Version'),
              subtitle: Text('${info.version} (${info.buildNumber})'),
            ),
            ListTile(
              title: const Text('Build mode'),
              subtitle: Text(_buildMode),
            ),
            ListTile(
              title: const Text('Environment'),
              subtitle: Text(Env.name),
            ),
            ListTile(title: const Text('API host'), subtitle: Text(host)),
            ListTile(
              leading: const Icon(Icons.description_outlined),
              title: const Text('Open-source licenses'),
              onTap: () => showLicensePage(context: context),
            ),
          ],
        );
      },
    ),
  );
}
