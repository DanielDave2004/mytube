import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mytube/player.dart';
import 'package:mytube/storage.dart';

import 'package:video_player/video_player.dart';
import 'package:mytube/video.dart';

class TestController extends VideoPlayerController {
  TestController() : super.asset('sample.mp4') {
    value = const VideoPlayerValue(
      duration: Duration(seconds: 100),
      size: Size(1920, 1080),
      isInitialized: true,
      isPlaying: true,
    );
  }
  bool released = false;
  bool started = false;
  final ready = Completer<void>();
  @override
  Future<void> initialize() => ready.future;
  @override
  Future<void> play() async {
    started = true;
    value = value.copyWith(isPlaying: true);
  }

  @override
  Future<void> pause() async {
    value = value.copyWith(isPlaying: false);
  }

  @override
  Future<void> dispose() async {
    released = true;
    await super.dispose();
  }

  @override
  Future<void> seekTo(Duration position) async {
    value = value.copyWith(position: position);
  }
}

void main() {
  late List<bool> rotationRequests;
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    rotationRequests = [];
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(media, (call) async {
      if (call.method == 'setVideoRotation') {
        rotationRequests.add(call.arguments as bool);
      }
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(media, null));
  });

  for (final path in ['Android back', 'toolbar back', 'back during loading']) {
    testWidgets('$path stops the video and releases the player', (
      tester,
    ) async {
      final controller = TestController();
      final loading = path == 'back during loading';
      if (loading) controller.value = const VideoPlayerValue.uninitialized();
      final clip = ClipInfo({
        'title': 'Test.mp4',
        'uri': 'test',
        'width': 1920,
        'height': 1080,
        'duration': 100000,
        'bytes': 500,
      });
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => PlayerPage(clip, controller: controller),
                  ),
                ),
                child: const Text('Open video'),
              ),
            ),
          ),
        ),
      );
      expect(rotationRequests, isEmpty);
      await tester.tap(find.text('Open video'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(rotationRequests, [true]);
      if (!loading) {
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        await controller.seekTo(const Duration(seconds: 25));
        for (final size in [const Size(360, 760), const Size(760, 360)]) {
          tester.view.physicalSize = size;
          await tester.pumpAndSettle();
          expect(controller.value.position.inSeconds, 25);
          expect(controller.value.isPlaying, isTrue);
          expect(rotationRequests, [true]);
        }
      }
      if (path == 'toolbar back') {
        await tester.tap(find.byTooltip('Back'));
      } else {
        await tester.binding.handlePopRoute();
      }
      await tester.pump();
      expect(controller.value.isPlaying, isFalse);
      if (loading) controller.ready.complete();
      await tester.pumpAndSettle();
      expect(find.text('Open video'), findsOneWidget);
      expect(find.byType(PlayerPage), findsNothing);
      expect(controller.started, isFalse);
      expect(controller.released, isTrue);
      expect(rotationRequests, [true, false]);
    });
  }

  testWidgets('controls stay visible while seeking and hide after release', (
    tester,
  ) async {
    final controller = TestController();
    final clip = ClipInfo({
      'title': 'Sample.mp4',
      'uri': 'test',
      'width': 1920,
      'height': 1080,
      'duration': 100000,
      'bytes': 500,
    });
    await tester.pumpWidget(
      MaterialApp(home: PlayerPage(clip, controller: controller)),
    );
    final bar = find.byType(PlaybackTimeline);
    final rect = tester.getRect(bar);
    final finger = await tester.startGesture(
      Offset(rect.center.dx, rect.bottom - 28),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 4));
    expect(bar, findsOneWidget);
    expect(find.text('00:50'), findsWidgets);
    await finger.up();
    await tester.pump();
    expect(controller.value.position.inSeconds, 50);
    await tester.pump(const Duration(seconds: 4));
    expect(bar, findsNothing);
    const right = Offset(650, 300);
    await tester.tapAt(right);
    await tester.pump(const Duration(milliseconds: 90));
    await tester.tapAt(right);
    await tester.pump();
    expect(controller.value.position.inSeconds, 60);
    expect(bar, findsOneWidget);
    await tester.tap(find.byTooltip('Fill screen'));
    await tester.pump();
    expect(find.byTooltip('Fit video'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    expect(controller.released, isTrue);
    expect(rotationRequests, [true, false]);
    await tester.pump(const Duration(milliseconds: 500));
  });

  testWidgets('tap, hold, drag, clamp and cancel timeline gestures', (
    tester,
  ) async {
    final previews = <Duration>[];
    final seeks = <Duration>[];
    var cancellations = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: PlaybackTimeline(
              duration: const Duration(seconds: 100),
              position: const Duration(seconds: 10),
              buffered: const Duration(seconds: 30),
              onPreview: previews.add,
              onSeek: seeks.add,
              onCancel: () {
                cancellations++;
              },
            ),
          ),
        ),
      ),
    );
    final rect = tester.getRect(find.byType(PlaybackTimeline));
    final center = Offset(rect.center.dx, rect.bottom - 28);
    await tester.tapAt(center);
    expect(seeks.single.inSeconds, 50);
    final drag = await tester.startGesture(center);
    await tester.pump(const Duration(seconds: 4));
    await drag.moveTo(center + const Offset(140, 0));
    await tester.pump();
    expect(previews.last.inSeconds, greaterThan(50));
    expect(seeks.length, 1);
    await drag.moveTo(Offset(rect.right + 15, center.dy));
    await drag.up();
    expect(seeks.last.inSeconds, 100);
    final cancel = await tester.startGesture(center);
    await cancel.cancel();
    expect(cancellations, 1);
    expect(seeks.length, 2);
  });
}
