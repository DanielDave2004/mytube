import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import 'storage.dart' show media;
import 'theme.dart';
import 'video.dart';

class PlayerPage extends StatefulWidget {
  const PlayerPage(this.video, {super.key, this.controller});
  final ClipInfo video;
  final VideoPlayerController? controller;
  @override
  State<PlayerPage> createState() => _PlayerPageState();
}

class _PlayerPageState extends State<PlayerPage> {
  late final VideoPlayerController player;
  bool exiting = false;
  bool failed = false;

  Timer? hideTimer;
  bool visible = true;
  bool speedMenuOpen = false;
  bool wasPlaying = false;
  bool fill = false;
  int skipSeconds = 10;
  Duration? preview;

  @override
  void initState() {
    super.initState();
    unawaited(setVideoRotation(true));
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    player =
        widget.controller ??
        VideoPlayerController.contentUri(Uri.parse(widget.video.uri));
    wasPlaying = player.value.isPlaying;
    player.addListener(playbackChanged);
    if (player.value.isInitialized) {
      scheduleHide();
    } else {
      unawaited(startVideo());
    }
  }

  Future<void> setVideoRotation(bool enabled) async {
    try {
      await media.invokeMethod<void>('setVideoRotation', enabled);
    } on PlatformException catch (error) {
      // Playback still works if the window manager refuses rotation.
      debugPrint('Video rotation unavailable: $error');
    } on MissingPluginException {
      debugPrint('Video rotation requires the updated Android activity.');
    }
  }

  Future<void> startVideo() async {
    try {
      await player.initialize();
      if (!mounted || exiting) return;
      await player.play();
    } catch (_) {
      if (mounted && !exiting) setState(() => failed = true);
    }
  }

  // Stop audio as soon as the route pops, before its exit animation finishes.
  void stopPlayback() {
    if (exiting) return;
    exiting = true;
    unawaited(setVideoRotation(false));
    hideTimer?.cancel();
    if (player.value.isInitialized) unawaited(player.pause());
  }

  void playbackChanged() {
    if (exiting || wasPlaying == player.value.isPlaying) return;
    wasPlaying = player.value.isPlaying;
    reveal();
  }

  void scheduleHide() {
    hideTimer?.cancel();
    if (exiting ||
        !player.value.isPlaying ||
        preview != null ||
        speedMenuOpen) {
      return;
    }
    hideTimer = Timer(const Duration(seconds: 3), () {
      if (mounted && !MediaQuery.accessibleNavigationOf(context)) {
        setState(() => visible = false);
      }
    });
  }

  void reveal() {
    setState(() => visible = true);
    scheduleHide();
  }

  void skip(int seconds) {
    final value = player.value;
    final target = value.position + Duration(seconds: seconds);
    player.seekTo(
      Duration(
        milliseconds: target.inMilliseconds.clamp(
          0,
          value.duration.inMilliseconds,
        ),
      ),
    );
    reveal();
  }

  @override
  void dispose() {
    hideTimer?.cancel();
    if (!exiting) unawaited(setVideoRotation(false));
    player.removeListener(playbackChanged);
    unawaited(player.dispose());
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  Widget header() => Row(
    children: [
      IconButton(
        tooltip: 'Back',
        onPressed: () => Navigator.pop(context),
        icon: const Icon(Icons.arrow_back, size: 24),
      ),
      Expanded(
        child: Text(
          widget.video.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      PopupMenuButton<double>(
        tooltip: 'Playback speed',
        initialValue: player.value.playbackSpeed,
        onOpened: () {
          speedMenuOpen = true;
          hideTimer?.cancel();
        },
        onCanceled: () {
          speedMenuOpen = false;
          reveal();
        },
        onSelected: (speed) {
          speedMenuOpen = false;
          player.setPlaybackSpeed(speed);
          reveal();
        },
        itemBuilder: (_) => [
          for (final n in [0.5, 0.75, 1.0, 1.25, 1.5, 2.0])
            PopupMenuItem(value: n, child: Text('$n×')),
        ],
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Text(
            '${player.value.playbackSpeed}×',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ),
      IconButton(
        tooltip: fill ? 'Fit video' : 'Fill screen',
        onPressed: () {
          setState(() => fill = !fill);
          scheduleHide();
        },
        icon: Icon(fill ? Icons.fit_screen : Icons.crop_free),
      ),
    ],
  );

  Widget transport(VideoPlayerValue value) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      IconButton(
        tooltip: 'Back 10 seconds',
        onPressed: () => skip(-10),
        icon: const Icon(Icons.replay_10, size: 30),
      ),
      const SizedBox(width: 18),
      Material(
        shape: const CircleBorder(),
        color: Colors.white,
        child: IconButton(
          tooltip: value.isCompleted
              ? 'Replay'
              : value.isPlaying
              ? 'Pause'
              : 'Play',
          iconSize: 38,
          color: Colors.black,
          padding: const EdgeInsets.all(11),
          icon: Icon(
            value.isCompleted
                ? Icons.replay_rounded
                : value.isPlaying
                ? Icons.pause_rounded
                : Icons.play_arrow_rounded,
          ),
          onPressed: () async {
            if (value.isPlaying) {
              await player.pause();
              return;
            }
            if (value.isCompleted) await player.seekTo(Duration.zero);
            if (mounted && !exiting) await player.play();
          },
        ),
      ),
      const SizedBox(width: 18),
      IconButton(
        tooltip: 'Forward 10 seconds',
        onPressed: () => skip(10),
        icon: const Icon(Icons.forward_10, size: 30),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) => PopScope<void>(
    onPopInvokedWithResult: (didPop, result) {
      if (didPop) stopPlayback();
    },
    child: Theme(
      data: ThemeData.dark(),
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: ValueListenableBuilder(
            valueListenable: player,
            child: VideoPlayer(player),
            builder: (context, value, video) {
              if (failed || value.hasError || !value.isInitialized) {
                final error = failed || value.hasError;
                return Column(
                  children: [
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: BackButton(),
                    ),
                    Expanded(
                      child: Center(
                        child: error
                            ? const Text('Unable to play this video.')
                            : const CircularProgressIndicator(color: red),
                      ),
                    ),
                  ],
                );
              }
              final shown = visible || !value.isPlaying || preview != null;
              return Stack(
                fit: StackFit.expand,
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      if (!visible) {
                        reveal();
                        return;
                      }
                      if (value.isPlaying) setState(() => visible = false);
                    },
                    onDoubleTapDown: (details) {
                      skipSeconds =
                          details.localPosition.dx <
                              MediaQuery.sizeOf(context).width / 2
                          ? -10
                          : 10;
                    },
                    onDoubleTap: () => skip(skipSeconds),
                    child: ClipRect(
                      child: FittedBox(
                        fit: fill ? BoxFit.cover : BoxFit.contain,
                        child: SizedBox(
                          width: 100 * value.aspectRatio,
                          height: 100,
                          child: video,
                        ),
                      ),
                    ),
                  ),
                  if (shown) ...[
                    const IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black87,
                              Colors.black12,
                              Colors.black12,
                              Colors.black87,
                            ],
                            stops: [0, .28, .7, 1],
                          ),
                        ),
                      ),
                    ),
                    Align(alignment: Alignment.topCenter, child: header()),
                    Center(
                      child: preview != null
                          ? Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black87,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                clock(preview!),
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            )
                          : value.isBuffering
                          ? const CircularProgressIndicator(color: red)
                          : transport(value),
                    ),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: PlaybackTimeline(
                        duration: value.duration,
                        position: preview ?? value.position,
                        buffered: value.buffered.isEmpty
                            ? Duration.zero
                            : value.buffered.last.end,
                        onPreview: (time) {
                          hideTimer?.cancel();
                          setState(() => preview = time);
                        },
                        onSeek: (time) async {
                          try {
                            await player.seekTo(time);
                          } finally {
                            if (mounted) {
                              setState(() => preview = null);
                              scheduleHide();
                            }
                          }
                        },
                        onCancel: () {
                          setState(() => preview = null);
                          scheduleHide();
                        },
                      ),
                    ),
                  ] else if (value.isBuffering)
                    const IgnorePointer(
                      child: Center(
                        child: CircularProgressIndicator(color: red),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    ),
  );
}

/// Keep the full row touchable even when the visible track is thin.
class PlaybackTimeline extends StatefulWidget {
  const PlaybackTimeline({
    super.key,
    required this.duration,
    required this.position,
    required this.buffered,
    required this.onPreview,
    required this.onSeek,
    required this.onCancel,
  });
  final Duration duration, position, buffered;
  final ValueChanged<Duration> onPreview, onSeek;
  final VoidCallback onCancel;
  @override
  State<PlaybackTimeline> createState() => _PlaybackTimelineState();
}

class _PlaybackTimelineState extends State<PlaybackTimeline> {
  int? pointer;
  Duration at(double x, double width) => Duration(
    milliseconds:
        (widget.duration.inMilliseconds *
                ((x - 8) / (width - 16)).clamp(0.0, 1.0))
            .round(),
  );
  @override
  Widget build(BuildContext context) {
    final total = widget.duration.inMilliseconds;
    double fraction(Duration d) =>
        total <= 0 ? 0 : (d.inMilliseconds / total).clamp(0.0, 1.0);
    final played = fraction(widget.position);
    Duration adjusted(int delta) => Duration(
      milliseconds: (widget.position.inMilliseconds + delta).clamp(0, total),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(clock(widget.position)),
                Text(clock(widget.duration)),
              ],
            ),
          ),
          Semantics(
            label: 'Video position',
            value: clock(widget.position),
            slider: true,
            increasedValue: clock(adjusted(10000)),
            decreasedValue: clock(adjusted(-10000)),
            onIncrease: total > 0 ? () => widget.onSeek(adjusted(10000)) : null,
            onDecrease: total > 0
                ? () => widget.onSeek(adjusted(-10000))
                : null,
            child: SizedBox(
              height: 48,
              child: LayoutBuilder(
                builder: (ctx, box) {
                  final width = box.maxWidth;
                  return Listener(
                    behavior: HitTestBehavior.opaque,
                    onPointerDown: (e) {
                      if (pointer != null || total <= 0 || width <= 16) return;
                      setState(() => pointer = e.pointer);
                      widget.onPreview(at(e.localPosition.dx, width));
                    },
                    onPointerMove: (e) {
                      if (pointer == e.pointer) {
                        widget.onPreview(at(e.localPosition.dx, width));
                      }
                    },
                    onPointerUp: (e) {
                      if (pointer != e.pointer) return;
                      setState(() => pointer = null);
                      widget.onSeek(at(e.localPosition.dx, width));
                    },
                    onPointerCancel: (e) {
                      if (pointer == e.pointer) {
                        setState(() => pointer = null);
                        widget.onCancel();
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.centerLeft,
                        children: [
                          for (final (ratio, color) in [
                            (1.0, Colors.white30),
                            (fraction(widget.buffered), Colors.white54),
                            (played, red),
                          ])
                            FractionallySizedBox(
                              widthFactor: ratio,
                              child: Container(
                                height: pointer == null ? 4 : 6,
                                decoration: BoxDecoration(
                                  color: color,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          Positioned(
                            left:
                                played * (width - 16) -
                                (pointer == null ? 7 : 9),
                            child: Container(
                              width: pointer == null ? 14 : 18,
                              height: pointer == null ? 14 : 18,
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
