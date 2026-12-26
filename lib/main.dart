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
const icons = [
  Icons.play_arrow_rounded,
  Icons.folder_outlined,
  Icons.history,
  Icons.star_border,
  Icons.settings_outlined,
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
            title: const Text('MyTube'),
            actions: [
              IconButton(
                tooltip: 'About',
                onPressed: () => about(context),
                icon: const Icon(Icons.info_outline),
              ),
            ],
          ),
          drawer: Drawer(
            child: SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  const ListTile(
                    leading: Icon(Icons.play_circle_fill, color: red),
                    title: Text(
                      'MyTube',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Divider(),
                  for (int i = 0; i < tabs.length; i++)
                    ListTile(
                      selected: i == tab,
                      leading: Icon(icons[i]),
                      title: Text(tabs[i]),
                      onTap: () {
                        Navigator.pop(context);
                        select(i);
                      },
                    ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.info_outline),
                    title: const Text('About MyTube'),
                    onTap: () {
                      Navigator.pop(context);
                      about(context);
                    },
                  ),
                ],
              ),
            ),
          ),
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
          bottomNavigationBar: NavigationBar(
            selectedIndex: tab,
            onDestinationSelected: select,
            destinations: [
              for (int i = 0; i < tabs.length; i++)
                NavigationDestination(
                  icon: Icon(icons[i]),
                  selectedIcon: Icon(icons[i], color: Colors.white),
                  label: tabs[i],
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
