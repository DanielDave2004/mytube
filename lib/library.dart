import 'package:material_ui/material_ui.dart';

import 'folders.dart';
import 'storage.dart';
import 'theme.dart';
import 'video.dart';
import 'widgets.dart';

const sorts = [
  'Newest first',
  'Oldest first',
  'Name',
  'Longest first',
  'Largest first',
];

class LibraryView extends StatelessWidget {
  const LibraryView({
    super.key,
    required this.store,
    required this.videos,
    required this.currentUri,
    required this.tab,
    required this.title,
    required this.bucket,
    required this.error,
    required this.access,
    required this.busy,
    required this.search,
    required this.changed,
    required this.scan,
    required this.openFolder,
    required this.play,
  });
  final LibraryStore store;
  final List<ClipInfo> videos;
  final String? currentUri;
  final int tab;
  final String title;
  final String? bucket;
  final String? error;
  final String access;
  final bool busy;
  final TextEditingController search;
  final VoidCallback changed;
  final Future<void> Function({bool request}) scan;
  final ValueChanged<String?> openFolder;
  final ValueChanged<ClipInfo> play;
  bool get grid => store.grid;
  int get sort => store.sort;
  List<String> get stars => store.stars;
  List<String> get history => store.history;
  Widget tile(ClipInfo video) => VideoTile(
    video: video,
    active: currentUri == video.uri,
    grid: grid,
    liked: stars.contains(video.uri),
    play: play,
    favorite: (v) {
      store.toggleFavorite(v);
      changed();
    },
  );
  List<ClipInfo> get filtered {
    final query = search.text.trim().toLowerCase();
    var result = videos
        .where(
          (v) =>
              v.name.toLowerCase().contains(query) &&
              (tab != 3 || stars.contains(v.uri)) &&
              (bucket == null || bucket == v.bucket),
        )
        .toList();
    if (tab == 2) {
      final byUri = {for (final v in result) v.uri: v};
      return [
        for (final id in history)
          if (byUri.containsKey(id)) byUri[id]!,
      ];
    }
    switch (sort) {
      case 1:
        return result.reversed.toList();
      case 2:
        result.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
      case 3:
        result.sort((a, b) => b.duration.compareTo(a.duration));
      case 4:
        result.sort((a, b) => b.bytes.compareTo(a.bytes));
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    if (busy) return const Center(child: CircularProgressIndicator(color: red));
    if (error != null || access == 'denied') {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.video_library_outlined, size: 48, color: red),
              const SizedBox(height: 14),
              Text(
                error ?? 'Allow video access to browse and play videos on this device.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => scan(request: true),
                child: const Text('Allow Video Access'),
              ),
              TextButton(
                onPressed: () => media.invokeMethod('settings'),
                child: const Text('Open App Settings'),
              ),
            ],
          ),
        ),
      );
    }
    final list = filtered;
    final groups = tab == 1 && bucket == null
        ? groupByFolder(list)
        : <List<ClipInfo>>[];
    final heading = bucket != null
        ? videos.firstWhere((v) => v.bucket == bucket).folder
        : tab == 0
        ? 'All Videos'
        : title;
    OutlineInputBorder pill(Color color, double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(28),
      borderSide: BorderSide(color: color, width: width),
    );
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Column(
        children: [
          TextField(
            controller: search,
            textInputAction: TextInputAction.search,
            onChanged: (_) => changed(),
            decoration: InputDecoration(
              hintText: tab == 3
                  ? 'Search favorites'
                  : tab == 2
                  ? 'Search history'
                  : 'Search videos',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: search.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear',
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        search.clear();
                        changed();
                      },
                    ),
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
              border: pill(borderColorOf(context), 1),
              enabledBorder: pill(borderColorOf(context), 1),
              focusedBorder: pill(scheme.secondary, 2),
            ),
          ),
          if (access == 'limited')
            TextButton(
              onPressed: () => scan(request: true),
              child: const Text('Limited access · Select more videos'),
            ),
          Padding(
            padding: const EdgeInsets.only(left: 6, bottom: 2),
            child: Row(
              children: [
                if (bucket != null)
                  BackButton(onPressed: () => openFolder(null)),
                Expanded(
                  child: Text(
                    heading,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  '${list.length} video${list.length == 1 ? "" : "s"}',
                  style: TextStyle(fontSize: 13, color: mutedColorOf(context)),
                ),
                if (tab != 2)
                  PopupMenuButton<int>(
                    tooltip: 'Sort',
                    icon: const Icon(Icons.sort),
                    initialValue: sort,
                    onSelected: (i) {
                      store.sort = i;
                      changed();
                      store.save();
                    },
                    itemBuilder: (_) => [
                      for (int i = 0; i < sorts.length; i++)
                        PopupMenuItem(value: i, child: Text(sorts[i])),
                    ],
                  ),
                if (tab != 1 || bucket != null)
                  IconButton(
                    tooltip: grid ? 'List View' : 'Grid View',
                    onPressed: () {
                      store.grid = !grid;
                      changed();
                      store.save();
                    },
                    icon: Icon(grid ? Icons.list : Icons.grid_view),
                  ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: scan,
              child: list.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        const SizedBox(height: 80),
                        Center(
                          child: Text(
                            search.text.isNotEmpty
                                ? 'No matching videos'
                                : tab == 2
                                ? 'No watch history'
                                : tab == 3
                                ? 'No favorites yet'
                                : 'No videos found',
                          ),
                        ),
                      ],
                    )
                  : groups.isNotEmpty
                  ? FolderList(groups: groups, onOpen: openFolder)
                  : grid
                  ? LayoutBuilder(
                      builder: (ctx, box) {
                        final cols = (box.maxWidth / 165).floor().clamp(2, 6);
                        final width = (box.maxWidth - 10 * (cols - 1)) / cols;
                        return GridView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          itemCount: list.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: cols,
                                crossAxisSpacing: 10,
                                mainAxisSpacing: 10,
                                mainAxisExtent:
                                    (width - 20) * 9 / 16 +
                                    32 +
                                    MediaQuery.textScalerOf(ctx).scale(44),
                              ),
                          itemBuilder: (_, i) => tile(list[i]),
                        );
                      },
                    )
                  : ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: list.length,
                      itemBuilder: (_, i) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: tile(list[i]),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
