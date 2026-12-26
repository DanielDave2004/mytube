import 'package:material_ui/material_ui.dart';

import 'storage.dart';
import 'widgets.dart';
import 'theme.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({
    super.key,
    required this.store,
    required this.videoCount,
    required this.access,
    required this.refresh,
    required this.changed,
  });
  final LibraryStore store;
  final String access;
  final VoidCallback refresh;
  final VoidCallback changed;

  final int videoCount;
  Widget _label(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 12, 6, 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: mutedColorOf(context),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final muted = mutedColorOf(context);
    final divider = Divider(height: 1, color: borderColorOf(context));
    final permission = switch (access) {
      'all' => 'All videos',
      'limited' => 'Selected videos',
      'denied' => 'Access denied',
      _ => 'Checking access',
    };
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        _label(context, 'Appearance'),
        LibraryCard(
          child: SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text(
              'Dark Mode',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              store.dark ? 'On' : 'Off',
              style: TextStyle(color: muted),
            ),
            value: store.dark,
            thumbIcon: const WidgetStatePropertyAll(Icon(null)),
            thumbColor: const WidgetStatePropertyAll(Colors.white),
            trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
            inactiveTrackColor: const Color(0xffa47c81),
            activeTrackColor: red,
            onChanged: (value) {
              store.dark = value;
              changed();
              store.save();
            },
          ),
        ),
        _label(context, 'Storage'),
        LibraryCard(
          child: ListTile(
            leading: const Icon(Icons.video_library_outlined),
            title: const Text(
              'Local Videos',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            trailing: Text(
              '$videoCount',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
        ),
        _label(context, 'Data Management'),
        LibraryCard(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.refresh),
                title: const Text('Refresh Library'),
                onTap: refresh,
              ),
              divider,
              ListTile(
                leading: const Icon(Icons.folder_outlined),
                title: const Text('Video Access'),
                subtitle: Text(permission),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => media.invokeMethod('settings'),
              ),
            ],
          ),
        ),
        _label(context, 'About'),
        LibraryCard(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text(
                  'MyTube 1.0.0',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  'Offline video player',
                  style: TextStyle(color: muted),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => about(context),
              ),
              divider,
              ListTile(
                leading: const Icon(Icons.code),
                title: const Text(
                  'Developed by',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  'Daniel Dave Umali',
                  style: TextStyle(color: muted),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
