import 'package:material_ui/material_ui.dart';

import 'storage.dart';
import 'widgets.dart';
import 'theme.dart';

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

  Widget _toggle(
    BuildContext context,
    String title,
    IconData icon,
    bool enabled,
    ValueChanged<bool> update,
  ) => SwitchListTile(
    thumbIcon: const WidgetStatePropertyAll(Icon(null)),
    thumbColor: const WidgetStatePropertyAll(Colors.white),
    trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    inactiveTrackColor: const Color(0xffa47c81),
    activeTrackColor: red,
    secondary: Icon(icon),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
    subtitle: Text(
      enabled ? 'On' : 'Off',
      style: TextStyle(color: mutedColorOf(context)),
    ),
    value: enabled,
    onChanged: (value) {
      update(value);
      changed();
      store.save();
    },
  );
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
    children: [
      _label(context, 'Appearance'),
      LibraryCard(
        child: Column(
          children: [
            _toggle(
              context,
              'Dark Mode',
              Icons.dark_mode_outlined,
              store.dark,
              (v) => store.dark = v,
            ),
            const Divider(height: 1, indent: 56),
            _toggle(
              context,
              'Grid View',
              Icons.grid_view_rounded,
              store.grid,
              (v) => store.grid = v,
            ),
          ],
        ),
      ),
      _label(context, 'Library'),
      LibraryCard(
        child: Column(
          children: [
            ListTile(
              leading: const Icon(Icons.video_library_outlined),
              title: const Text('Video Access'),
              subtitle: Text(switch (access) {
                'all' => 'All videos',
                'limited' => 'Selected videos',
                'denied' => 'Access denied',
                _ => 'Checking access',
              }),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => media.invokeMethod('settings'),
            ),
            const Divider(height: 1, indent: 56),
            ListTile(
              leading: const Icon(Icons.refresh),
              title: const Text('Refresh Library'),
              onTap: refresh,
            ),
            const Divider(height: 1, indent: 56),
            ListTile(
              title: const Text('Clear History'),
              leading: const Icon(Icons.history),
              enabled: store.history.isNotEmpty,
              onTap: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Clear History?'),
                    content: const Text(
                      'Your videos will stay on this device.',
                    ),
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
          ],
        ),
      ),
      _label(context, 'About'),
      LibraryCard(
        child: ListTile(
          leading: const Icon(Icons.info_outline),
          title: const Text('About MyTube'),
          subtitle: const Text('1.0.0 • Portfolio Demo Project'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => about(context),
        ),
      ),
    ],
  );
}
