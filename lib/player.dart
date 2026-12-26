import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import 'theme.dart';
import 'video.dart';
import 'widgets.dart';

class PlayerPage extends StatefulWidget {
  const PlayerPage(this.video, this.player, {super.key});
  final ClipInfo video;
  final VideoPlayerController player;
  @override
  State<PlayerPage> createState() => _PlayerPageState();
}

class _PlayerPageState extends State<PlayerPage> {
  bool visible = true;
  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.player;
    void jump(int delta) =>
        p.seekTo(p.value.position + Duration(seconds: delta));
    return Theme(
      data: ThemeData.dark(),
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: ValueListenableBuilder(
            valueListenable: p,
            builder: (context, v, child) => Stack(
              fit: StackFit.expand,
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => visible = !visible),
                  child: Center(
                    child: v.hasError
                        ? const Text('Unable to play this video')
                        : AspectRatio(aspectRatio: v.aspectRatio, child: child),
                  ),
                ),
                if (v.isBuffering)
                  const Center(child: CircularProgressIndicator(color: red)),
                if (visible || !v.isPlaying) ...[
                  Align(
                    alignment: Alignment.topCenter,
                    child: ColoredBox(
                      color: Colors.black54,
                      child: Row(
                        children: [
                          const BackButton(),
                          Expanded(
                            child: Text(
                              widget.video.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          PopupMenuButton<double>(
                            initialValue: v.playbackSpeed,
                            onSelected: p.setPlaybackSpeed,
                            itemBuilder: (_) => [
                              for (final n in [0.5, 1.0, 1.25, 1.5, 2.0])
                                PopupMenuItem(value: n, child: Text('$n×')),
                            ],
                            icon: const Icon(Icons.speed),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Center(
                    child: Material(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(32),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: () => jump(-10),
                            icon: const Icon(Icons.replay_10),
                          ),
                          playButton(p),
                          IconButton(
                            onPressed: () => jump(10),
                            icon: const Icon(Icons.forward_10),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      color: Colors.black54,
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Text(clock(v.position)),
                          const SizedBox(width: 10),
                          Expanded(
                            child: VideoProgressIndicator(
                              p,
                              allowScrubbing: true,
                              colors: const VideoProgressColors(
                                playedColor: red,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(clock(v.duration)),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
            child: VideoPlayer(p),
          ),
        ),
      ),
    );
  }
}
