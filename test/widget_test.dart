import 'package:flutter_test/flutter_test.dart';
import 'package:mytube/main.dart';
import 'package:mytube/storage.dart';

void main() {
  testWidgets('MyTube requests access before reading device videos', (
    tester,
  ) async {
    final messenger = tester.binding.defaultBinaryMessenger;
    final calls = <String>[];
    messenger.setMockMethodCallHandler(media, (call) async {
      calls.add(call.method);
      switch (call.method) {
        case 'load':
          return '{}';
        case 'access':
          return 'denied';
        case 'request':
          return 'all';
        case 'videos':
          return <Map<String, Object>>[];
        default:
          return null;
      }
    });
    addTearDown(() => messenger.setMockMethodCallHandler(media, null));

    await tester.pumpWidget(const MyTube());
    await tester.pumpAndSettle();

    expect(find.text('Allow Video Access'), findsOneWidget);
    expect(find.text('Open App Settings'), findsOneWidget);
    expect(calls, isNot(contains('videos')));

    await tester.tap(find.text('Allow Video Access'));
    await tester.pumpAndSettle();

    expect(calls, containsAllInOrder(['request', 'videos']));
    expect(find.text('Allow Video Access'), findsNothing);
    expect(find.text('No videos found'), findsOneWidget);
  });
}
