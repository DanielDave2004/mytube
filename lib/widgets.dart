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
    borderRadius: BorderRadius.circular(9),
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
                : const ColoredBox(
                    color: Colors.black12,
                    child: Icon(Icons.movie_outlined),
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
    required this.grid,
    required this.favorite,
    required this.play,
  });
  final ClipInfo video;
  final bool liked;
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
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
        Text(
          '${video.dimensions}  ·  ${video.size}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11,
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
      child: const SizedBox(
        width: 28,
        height: 40,
        child: Icon(Icons.more_vert, size: 19),
      ),
    );
    return Material(
      color: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Theme.of(context).dividerColor),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => play(video),
        onLongPress: () => favorite(video),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: grid
              ? Column(
                  children: [
                    Cover(video),
                    Expanded(
                      child: Row(
                        children: [
                          Expanded(child: label),
                          menu,
                        ],
                      ),
                    ),
                  ],
                )
              : Row(
                  children: [
                    SizedBox(
                      width: MediaQuery.sizeOf(context).width < 360 ? 72 : 98,
                      child: Cover(video),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: label),
                    IconButton(
                      onPressed: () => favorite(video),
                      icon: Icon(
                        liked ? Icons.star : Icons.star_border,
                        color: liked ? red : null,
                      ),
                    ),
                    menu,
                  ],
                ),
        ),
      ),
    );
  }
}
