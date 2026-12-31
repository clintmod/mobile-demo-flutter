import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'build_info.dart';

void main() => runApp(const DemoApp());

class DemoApp extends StatelessWidget {
  const DemoApp({super.key, this.info = BuildInfo.current});

  final BuildInfo info;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pipeline Demo',
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      home: BuildInfoPage(info: info),
    );
  }
}

class BuildInfoPage extends StatelessWidget {
  const BuildInfoPage({super.key, required this.info});

  final BuildInfo info;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pipeline Demo')),
      body: ListView(
        children: info.isLocal
            ? const [ListTile(title: Text('Local build'))]
            : [
                _row('Build number', '${info.number}'),
                _row('Built at', '${info.builtAt ?? 'Unknown'}'),
                _commitRow(context),
              ],
      ),
    );
  }

  Widget _row(String label, String value) =>
      ListTile(title: Text(label), subtitle: Text(value));

  Widget _commitRow(BuildContext context) {
    final url = info.commitUrl;
    if (url == null) return _row('Commit', 'Unknown');
    return ListTile(
      title: const Text('Commit'),
      subtitle: Text(info.shortCommit),
      trailing: const Icon(Icons.open_in_new),
      onTap: () => _open(context, url),
    );
  }

  Future<void> _open(BuildContext context, Uri url) async {
    var opened = false;
    try {
      // In the browser, not inside the app.
      opened = await launchUrl(url, mode: LaunchMode.externalApplication);
    } on PlatformException {
      // Android throws when there's no browser. iOS returns false.
    }
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Couldn't open GitHub")));
    }
  }
}
