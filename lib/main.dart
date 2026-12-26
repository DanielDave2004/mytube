import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import 'library.dart';
import 'mini_player.dart';
import 'player.dart';
import 'settings.dart';
import 'storage.dart';
import 'theme.dart';
import 'video.dart';
import 'widgets.dart';

void main() => runApp(const MyTube());

const tabs = ['Videos', 'Folders', 'History', 'Favorites', 'Settings'];
// History and Favorites are drawer-only views of the Videos library.
const bottomTabs = [0, 1, 4];
const tabIcons = [
  VideoTabIcon(),
  Icon(Icons.folder_outlined),
  Icon(Icons.history),
  Icon(Icons.star_border),
  Icon(Icons.settings_outlined),
];

class MyTube extends StatefulWidget {
  const MyTube({super.key});
  @override
  State<MyTube> createState() => _MyTubeState();
}

class _MyTubeState extends State<MyTube> with WidgetsBindingObserver {
  final nav = GlobalKey<NavigatorState>();
  final messenger = GlobalKey<ScaffoldMessengerState>();
  final search = TextEditingController();
  List<ClipInfo> videos = [];
  final store = LibraryStore();
  int tab = 0;
  bool busy = true, opening = false, scanning = false;
  void changed() => setState(() {});
  String? bucket, error;
  String access = 'unknown';
  ClipInfo? current;
  VideoPlayerController? player;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    load();
  }

  Future<void> load() async {
    try {
      await store.load();
    } catch (_) {
      showMessage(messenger, 'Could not restore preferences');
    }
    if (mounted) await scan();
  }

  Future<void> scan({bool request = false}) async {
    if (scanning) return;
    scanning = true;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      access =
          await media.invokeMethod<String>(request ? 'request' : 'access') ??
          'denied';
      final rows = access == 'denied'
          ? []
          : await media.invokeListMethod<Map>('videos') ?? [];
      videos = [for (final row in rows) ClipInfo(row)];
      if (!videos.any((v) => v.bucket == bucket)) bucket = null;
    } catch (_) {
      error = 'Could not read videos. Check access and try again.';
    } finally {
      scanning = false;
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !scanning && !busy) scan();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    search.dispose();
    player?.dispose();
    super.dispose();
  }

  void select(int index) => setState(() {
    tab = index;
    bucket = null;
    search.clear();
  });
  void close() {
    final old = player;
    setState(() {
      player = null;
      current = null;
    });
    old?.dispose();
  }

  Future<void> play(ClipInfo video) async {
    if (opening) return;
    if (current?.uri != video.uri || player!.value.hasError) {
      close();
      setState(() => opening = true);
      final next = VideoPlayerController.contentUri(Uri.parse(video.uri));
      try {
        await next.initialize();
        if (!mounted) {
          await next.dispose();
          return;
        }
        await next.play();
        if (!mounted) {
          await next.dispose();
          return;
        }
        player = next;
        current = video;
        store.record(video);
      } catch (_) {
        await next.dispose();
        showMessage(
          messenger,
          'Cannot play this file. Check its format and video access.',
        );
        return;
      } finally {
        if (mounted) setState(() => opening = false);
      }
    }
    if (mounted) {
      await nav.currentState!.push(
        MaterialPageRoute(builder: (_) => PlayerPage(video, player!)),
      );
    }
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    navigatorKey: nav,
    scaffoldMessengerKey: messenger,
    theme: appTheme(store.dark),
    title: 'MyTube',
    debugShowCheckedModeBanner: false,
    home: Builder(
      builder: (context) => PopScope(
        canPop: bucket == null && tab == 0,
        onPopInvokedWithResult: (popped, result) {
          if (!popped) select(bucket != null ? 1 : 0);
        },
        child: Scaffold(
          appBar: AppBar(
            title: const Text(
              'MyTube',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 22),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Divider(height: 1, color: borderColorOf(context)),
            ),
            actions: [
              IconButton(
                tooltip: 'About',
                onPressed: () => about(context),
                icon: const Icon(Icons.info_outline),
              ),
              const SizedBox(width: 4),
            ],
          ),

          drawer: buildDrawer(context),
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                if (opening) const LinearProgressIndicator(color: red),
                Expanded(
                  child: tab == 4
                      ? SettingsPage(
                          store: store,
                          access: access,
                          changed: changed,
                          refresh: () async {
                            await scan();
                            if (mounted) select(0);
                          },
                        )
                      : LibraryView(
                          store: store,
                          videos: videos,
                          currentUri: current?.uri,
                          tab: tab,
                          title: tabs[tab],
                          bucket: bucket,
                          error: error,
                          access: access,
                          busy: busy,
                          search: search,
                          changed: changed,
                          scan: scan,
                          play: play,
                          openFolder: (id) {
                            if (id == null) {
                              select(1);
                            } else {
                              setState(() => bucket = id);
                            }
                          },
                        ),
                ),
                if (player != null)
                  MiniPlayer(
                    controller: player!,
                    video: current!,
                    play: play,
                    close: close,
                  ),
              ],
            ),
          ),
          bottomNavigationBar: DecoratedBox(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: borderColorOf(context))),
            ),
            child: Padding(
              padding: const EdgeInsets.only(top: 1),
              child: NavigationBar(
                selectedIndex: bottomTabs.contains(tab)
                    ? bottomTabs.indexOf(tab)
                    : 0,
                onDestinationSelected: (index) => select(bottomTabs[index]),
                destinations: [
                  for (final i in bottomTabs)
                    NavigationDestination(
                      icon: tabIcons[i],
                      selectedIcon: i == 0
                          ? const VideoTabIcon(selected: true)
                          : Icon(
                              i == 1 ? Icons.folder : Icons.settings,
                              color: Colors.white,
                            ),
                      label: tabs[i],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
  Widget buildDrawer(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final muted = mutedColorOf(context);
    final border = borderColorOf(context);

    Widget section(String title) => Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
      child: Text(
        title,
        style: TextStyle(
          color: muted,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );

    Widget statistic(String label, int count) => Expanded(
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '$count',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: scheme.secondary,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
    );

    final favorites = videos.where((v) => store.stars.contains(v.uri)).length;
    final folders = videos.map((v) => v.bucket).toSet().length;
    final counts = [
      videos.length,
      folders,
      videos.where((v) => store.history.contains(v.uri)).length,
      favorites,
    ];
    Widget destination(int i) => Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        selected: tab == i,
        selectedTileColor: selectedTintOf(context),
        selectedColor: selectedColorOf(context),
        leading: tabIcons[i],
        title: Text(
          tabs[i],
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        trailing: i < 4
            ? Text(
                '${counts[i]}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              )
            : null,
        onTap: () {
          Navigator.pop(context);
          select(i);
        },
      ),
    );
    return Drawer(
      width: MediaQuery.sizeOf(context).width.clamp(0.0, 300.0),
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(12, 14, 12, 8),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.asset(
                            'assets/images/app_icon/icon.png',
                            width: 48,
                            height: 48,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'MyTube',
                                style: TextStyle(
                                  fontSize: 21,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                'Your Video Library',
                                style: TextStyle(fontSize: 12, color: muted),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Close Menu',
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.fromLTRB(4, 16, 4, 18),
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 4,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.surface,
                      border: Border.all(color: border),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        statistic('Videos', videos.length),
                        statistic('Favorites', favorites),
                        statistic('Folders', folders),
                      ],
                    ),
                  ),
                  Divider(height: 1, color: border),
                  section('Library'),
                  for (int i = 0; i < 4; i++) destination(i),
                  Divider(height: 16, color: border),
                  section('Management'),
                  ListTile(
                    leading: const Icon(Icons.refresh),
                    title: const Text('Rescan Videos'),
                    onTap: () {
                      Navigator.pop(context);
                      scan();
                    },
                  ),
                  destination(4),
                ],
              ),
            ),
            Divider(height: 1, color: border),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'MyTube · Version 1.0.0',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Designed for offline viewing.',
                    style: TextStyle(fontSize: 12, color: muted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
