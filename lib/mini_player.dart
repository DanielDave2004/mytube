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

    builder: (context, value, _) => Material(
      color: Theme.of(context).colorScheme.surface,
      child: Column(
        children: [
          SizedBox(
            height: 2,
            child: VideoProgressIndicator(
              controller,
              allowScrubbing: true,
              colors: VideoProgressColors(
                playedColor: red,
                backgroundColor: borderColorOf(context),
              ),
              padding: EdgeInsets.zero,
            ),
          ),
          InkWell(
            onTap: () => play(video),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
              child: Row(
                children: [
                  SizedBox.square(
                    dimension: 44,
                    child: Cover(video, time: false),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          video.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${clock(value.position)} / ${clock(value.duration)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: mutedColorOf(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                  playButton(controller),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: close,
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
