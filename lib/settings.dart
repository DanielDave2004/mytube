import 'package:material_ui/material_ui.dart';

import 'storage.dart';
import 'widgets.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({
    super.key,
    required this.store,
    required this.access,
    required this.refresh,
    required this.changed,
  });
  final LibraryStore store;
  final String access;
  final VoidCallback refresh;
  final VoidCallback changed;
  @override
  Widget build(BuildContext context) => ListView(
    children: [
      SwitchListTile(
        title: const Text('Dark Mode'),
        value: store.dark,
        onChanged: (v) {
          store.dark = v;
          changed();
          store.save();
        },
      ),
      SwitchListTile(
        title: const Text('Grid View'),
        value: store.grid,
        onChanged: (v) {
          store.grid = v;
          changed();
          store.save();
        },
      ),
      ListTile(
        title: const Text('Video Access'),
        subtitle: Text(access),
        onTap: () => media.invokeMethod('settings'),
      ),
      ListTile(
        title: const Text('Refresh Library'),
        leading: const Icon(Icons.refresh),
        onTap: refresh,
      ),
      ListTile(
        title: const Text('Clear History'),
        leading: const Icon(Icons.history),
        enabled: store.history.isNotEmpty,
        onTap: () async {
          final ok = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Clear History?'),
              content: const Text('Your videos will stay on this device.'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Clear'),
                ),
              ],
            ),
          );
          if (ok == true && context.mounted) {
            store.clearHistory();
            changed();
          }
        },
      ),
      const Divider(),
      ListTile(
        leading: const Icon(Icons.info_outline),
        title: const Text('About MyTube'),
        subtitle: const Text('1.0.0 • Portfolio Demo Project'),
        onTap: () => about(context),
      ),
    ],
  );
}
