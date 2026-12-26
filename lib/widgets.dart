import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import 'storage.dart';
import 'theme.dart';
import 'video.dart';

Future<void> about(BuildContext context) async {
  await showDialog<void>(
    context: context,
    builder: (dialogContext) {
      final scheme = Theme.of(dialogContext).colorScheme;
      final muted = mutedColorOf(dialogContext);

      final compact =
          MediaQuery.sizeOf(dialogContext).height < 500 ||
          MediaQuery.textScalerOf(dialogContext).scale(16) > 22;
      return AlertDialog(
        scrollable: compact,
        insetPadding: EdgeInsets.symmetric(
          horizontal: MediaQuery.sizeOf(dialogContext).width < 340 ? 20 : 40,
          vertical: compact ? 8 : 24,
        ),

        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        icon: Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Image.asset(
              'assets/images/app_icon/icon.png',
              width: 64,
              height: 64,
            ),
          ),
        ),
        title: const Text(
          'MyTube',
          textAlign: TextAlign.center,
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Text(
                  'Version 1.0.0 · Portfolio Demo',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: muted),
                ),
              ),

              const SizedBox(height: 8),
              for (final (icon, label) in const [
                (Icons.play_circle_outline, 'Play videos offline'),
                (Icons.folder_outlined, 'Search or browse folders'),
                (Icons.speed, 'Seek and adjust speed'),
              ])
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(icon, size: 20, color: scheme.secondary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(label, style: const TextStyle(height: 1.4)),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(110, 44),
              textStyle: const TextStyle(
                fontFamily: 'Roboto',
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24),
            ),
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Got it'),
          ),
        ],
      );
    },
  );
}

void showVideoDetails(BuildContext context, ClipInfo video) {
  showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(video.name, maxLines: 3, overflow: TextOverflow.ellipsis),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final entry in {
              'Folder': video.folder,
              'Duration': clock(video.duration),
              'Resolution': video.dimensions,
              'File size': video.size,
            }.entries)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        entry.key,
                        style: TextStyle(color: mutedColorOf(ctx)),
                      ),
                    ),
                    Expanded(
                      child: Text(entry.value, textAlign: TextAlign.end),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Close'),
        ),
      ],
    ),
  );
}

void showMessage(GlobalKey<ScaffoldMessengerState> messenger, String text) {
  messenger.currentState
    ?..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(text), behavior: SnackBarBehavior.floating),
    );
}

class Cover extends StatefulWidget {
  const Cover(this.video, {super.key, this.time = true});
  final ClipInfo video;
  final bool time;
  @override
  State<Cover> createState() => _CoverState();
}

class _CoverState extends State<Cover> {
  Future<Uint8List?> read() =>
      media.invokeMethod<Uint8List>('thumbnail', widget.video.uri);
  late Future<Uint8List?> image = read();
  @override
  void didUpdateWidget(Cover old) {
    super.didUpdateWidget(old);
    if (old.video.uri != widget.video.uri) image = read();
  }

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(12),
    child: AspectRatio(
      aspectRatio: 16 / 9,
      child: Stack(
        fit: StackFit.expand,
        children: [
          FutureBuilder(
            key: ValueKey(widget.video.uri),
            future: image,
            builder: (context, s) => s.hasData
                ? Image.memory(s.data!, fit: BoxFit.cover)
                : ColoredBox(
                    color: selectedTintOf(context),
                    child: Icon(
                      Icons.movie_outlined,
                      color: selectedColorOf(context),
                    ),
                  ),
          ),
          if (widget.time)
            Positioned(
              bottom: 3,
              right: 3,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  clock(widget.video.duration),
                  style: const TextStyle(color: Colors.white, fontSize: 11),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

class VideoTile extends StatelessWidget {
  const VideoTile({
    super.key,
    required this.video,

    required this.grid,

    required this.play,
  });
  final ClipInfo video;

  final bool grid;

  final ValueChanged<ClipInfo> play;
  @override
  Widget build(BuildContext context) {
    final label = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          video.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Text(
          grid
              ? '${video.resolution} · ${video.size}'
              : '${clock(video.duration)}  ·  ${video.size}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );

    final details = IconButton(
      tooltip: 'Video Details',
      padding: EdgeInsets.zero,
      style: IconButton.styleFrom(
        minimumSize: Size(grid ? 32 : 44, 40),
        tapTargetSize: grid
            ? MaterialTapTargetSize.shrinkWrap
            : MaterialTapTargetSize.padded,
      ),
      icon: Icon(Icons.info_outline, size: 20, color: mutedColorOf(context)),
      onPressed: () => showVideoDetails(context, video),
    );
    return LibraryCard(
      child: InkWell(
        onTap: () => play(video),
        onLongPress: () => showVideoDetails(context, video),
        child: Padding(
          padding: EdgeInsets.all(grid ? 10 : 12),
          child: grid
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Cover(video),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(child: label),
                        details,
                      ],
                    ),
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: MediaQuery.sizeOf(context).width < 350 ? 64 : 76,
                      height: 48,
                      child: Cover(video, time: false),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: label),
                    details,
                  ],
                ),
        ),
      ),
    );
  }
}

class LibraryCard extends StatelessWidget {
  const LibraryCard({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surface,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(color: borderColorOf(context)),
    ),
    child: child,
  );
}

class VideoTabIcon extends StatelessWidget {
  const VideoTabIcon({super.key, this.selected = false});
  final bool selected;
  @override
  Widget build(BuildContext context) {
    final color = selected
        ? Colors.white
        : IconTheme.of(context).color ??
              Theme.of(context).colorScheme.onSurface;
    return SizedBox.square(
      dimension: 24,
      child: Center(
        child: Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: color, width: 2),
            color: selected ? Colors.white : null,
          ),
          child: Icon(
            Icons.play_arrow_rounded,
            size: 16,
            color: selected ? red : color,
          ),
        ),
      ),
    );
  }
}
