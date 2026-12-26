import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mytube/main.dart';
import 'package:mytube/storage.dart';
import 'package:mytube/video.dart';
import 'package:mytube/widgets.dart';

void main() {
  testWidgets('restores original library data and saves changes', (
    tester,
  ) async {
    var saved =
        '{"dark":true,"grid":false,"sort":2,"stars":["a"],"history":["a","b"]}';
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(media, (call) async {
      if (call.method == 'load') return saved;
      if (call.method == 'save') saved = call.arguments as String;
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(media, null));
    final store = LibraryStore();
    await store.load();
    expect(store.history, ['a', 'b']);
    expect(store.stars, ['a']);
    store.record(
      ClipInfo({
        'uri': 'b',
        'duration': 1000,
        'bytes': 500,
        'width': 320,
        'height': 240,
      }),
    );
    await tester.pump();
    final restored = LibraryStore();
    await restored.load();
    expect(restored.history, ['b', 'a']);
    expect(restored.dark, isTrue);
    expect(restored.grid, isFalse);
    expect(restored.sort, 2);
    restored.clearHistory();
    await tester.pump();
    await store.load();
    expect(store.history, isEmpty);
    expect(store.stars, ['a']);
  });

  test('duration labels preserve hours', () {
    expect(clock(const Duration(seconds: 65)), '01:05');
    expect(clock(const Duration(seconds: 3723)), '1:02:03');
  });

  testWidgets('browse, search, favorite and switch layouts', (tester) async {
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(media, (call) async {
      switch (call.method) {
        case 'load':
          return '{}';
        case 'access':
          return 'all';
        case 'videos':
          return [
            for (final title in ['Coast', 'City'])
              {
                'uri': 'content://test/$title',
                'title': '$title.mp4',
                'duration': 10000,
                'bytes': 1048576,
                'width': 1920,
                'height': 1080,
                'bucket': '42',
                'folder': 'Camera',
              },
          ];
        default:
          return null;
      }
    });
    addTearDown(() => messenger.setMockMethodCallHandler(media, null));
    await tester.pumpWidget(const MyTube());
    await tester.pumpAndSettle();
    expect(find.text('City'), findsOneWidget);
    expect(find.byType(NavigationDestination), findsNWidgets(3));
    expect(find.text('History'), findsNothing);
    expect(find.text('Favorites'), findsNothing);
    expect(tester.getSize(find.byType(Cover).first), const Size(76, 48));
    await tester.enterText(find.byType(TextField), 'coast');
    await tester.pumpAndSettle();
    expect(find.text('City'), findsNothing);
    await tester.tap(find.byTooltip('Grid View'));
    await tester.pumpAndSettle();
    expect(find.byType(GridView), findsOneWidget);
    await tester.tap(find.byTooltip('List View'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.star_border).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Favorites'));
    await tester.pumpAndSettle();
    expect(find.text('Coast'), findsOneWidget);
    expect(find.text('City'), findsNothing);
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'History'));
    await tester.pumpAndSettle();
    expect(find.text('No watch history'), findsOneWidget);
    await tester.tap(find.text('Videos'));
    await tester.pumpAndSettle();
    expect(find.text('All Videos'), findsOneWidget);
    await tester.tap(find.text('Folders'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Camera'));
    await tester.pumpAndSettle();
    expect(find.text('City'), findsOneWidget);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark Mode'));
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.text('Dark Mode'))).brightness,
      Brightness.dark,
    );
  });
}
