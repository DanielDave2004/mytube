import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import 'theme.dart';
import 'video.dart';
import 'widgets.dart';

class MiniPlayer extends StatelessWidget {
  const MiniPlayer({
    super.key,
    required this.controller,
    required this.video,
    required this.play,
    required this.close,
  });
  final VideoPlayerController controller;
  final ClipInfo video;
  final ValueChanged<ClipInfo> play;
  final VoidCallback close;
  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: controller,
    builder: (context, value, _) => Column(
      children: [
        VideoProgressIndicator(
          controller,
          allowScrubbing: true,
          colors: const VideoProgressColors(
            playedColor: red,
            backgroundColor: Colors.black12,
          ),
          padding: EdgeInsets.zero,
        ),
        ListTile(
          onTap: () => play(video),
          dense: true,
          leading: SizedBox(width: 64, child: Cover(video, time: false)),
          title: Text(
            video.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text('${clock(value.position)} / ${clock(value.duration)}'),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              playButton(controller),
              IconButton(
                tooltip: 'Close',
                onPressed: close,
                icon: const Icon(Icons.close),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
