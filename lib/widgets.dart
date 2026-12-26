import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import 'storage.dart';
import 'theme.dart';
import 'video.dart';

void about(BuildContext context) => showAboutDialog(
  context: context,
  applicationName: 'MyTube',
  applicationVersion: '1.0.0',
  children: [
    const Text(
      'Portfolio Demo Project\nBrowse and play videos stored on your Android device.',
    ),
  ],
);

void showMessage(GlobalKey<ScaffoldMessengerState> messenger, String text) {
  messenger.currentState
    ?..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(text), behavior: SnackBarBehavior.floating),
    );
}

Widget playButton(VideoPlayerController player) => IconButton(
  tooltip: player.value.isPlaying ? 'Pause' : 'Play',
  icon: Icon(
    player.value.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
  ),
  onPressed: () async {
    if (player.value.isPlaying) {
      await player.pause();
      return;
    }
    if (player.value.isCompleted) await player.seekTo(Duration.zero);
    await player.play();
  },
);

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
    required this.liked,
    required this.active,
    required this.grid,
    required this.favorite,
    required this.play,
  });
  final ClipInfo video;
  final bool liked, active;
  final bool grid;
  final ValueChanged<ClipInfo> favorite;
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
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: active ? Theme.of(context).colorScheme.secondary : null,
          ),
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
    final menu = PopupMenuButton<int>(
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 170),
      onSelected: (i) {
        if (i == 0) {
          favorite(video);
          return;
        }
        showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(video.name),
            content: Text(
              '${video.folder}\n${video.dimensions}\n${video.size}\n${clock(video.duration)}',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Close'),
              ),
            ],
          ),
        );
      },
      itemBuilder: (_) => [
        PopupMenuItem(
          value: 0,
          child: Text(liked ? 'Remove from Favorites' : 'Add to Favorites'),
        ),
        const PopupMenuItem(value: 1, child: Text('Details')),
      ],

      tooltip: 'More',
      icon: const Icon(Icons.more_vert, size: 20),
      style: IconButton.styleFrom(
        minimumSize: Size(grid ? 30 : 48, 40),
        tapTargetSize: grid
            ? MaterialTapTargetSize.shrinkWrap
            : MaterialTapTargetSize.padded,
      ),
    );
    return LibraryCard(
      active: active,
      child: InkWell(
        onTap: () => play(video),
        onLongPress: () => favorite(video),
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
                        menu,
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
                    IconButton(
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 40,
                      ),
                      padding: EdgeInsets.zero,
                      tooltip: liked ? 'Remove from favorites' : 'Favorite',
                      icon: Icon(
                        liked ? Icons.star : Icons.star_border,
                        size: 20,
                        color: liked
                            ? Theme.of(context).colorScheme.secondary
                            : mutedColorOf(context),
                      ),
                      onPressed: () => favorite(video),
                    ),
                    menu,
                  ],
                ),
        ),
      ),
    );
  }
}

class LibraryCard extends StatelessWidget {
  const LibraryCard({super.key, required this.child, this.active = false});
  final Widget child;
  final bool active;
  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surface,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(
        color: active ? red : borderColorOf(context),
        width: active ? 1.5 : 1,
      ),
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
