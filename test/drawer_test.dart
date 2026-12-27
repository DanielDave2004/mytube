import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mytube/main.dart';
import 'package:mytube/storage.dart';

void main() {
  Future<void> launch(WidgetTester tester) async {
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      media,
      (call) async => switch (call.method) {
        'load' => '{}',
        'access' => 'all',
        'videos' => <Map<String, Object>>[],
        _ => null,
      },
    );
    addTearDown(() => messenger.setMockMethodCallHandler(media, null));
    await tester.pumpWidget(const MyTube());
    await tester.pumpAndSettle();
  }

  Future<void> openMenu(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
  }

  Finder row(String label) => find.widgetWithText(ListTile, label);
  int currentTab(WidgetTester tester) =>
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex;

  testWidgets(
    'Short drawer content stretches with its selection and springs back',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.reset);
      await launch(tester);
      await openMenu(tester);
      final tile = row('Videos');
      final footer = find.text('Designed for offline viewing.');
      final footerTop = tester.getTopLeft(footer);
      final original = tester.getRect(tile);
      final inkSurface = find
          .ancestor(of: tile, matching: find.byType(Material))
          .first;
      final surface = tester.getRect(inkSurface);
      final gesture = await tester.startGesture(original.center);
      await gesture.moveBy(const Offset(0, 40));
      await tester.pump();
      await gesture.moveBy(const Offset(0, 95));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      expect(tester.getRect(tile).height, greaterThan(original.height));
      expect(
        tester.getRect(inkSurface).height / surface.height,
        closeTo(tester.getRect(tile).height / original.height, 0.001),
      );
      expect(tester.getTopLeft(footer), footerTop);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(tester.getRect(tile), original);
      expect(tester.widget<ListTile>(tile).selected, isTrue);
    },
  );

  testWidgets('Closing the drawer with Back keeps the current tab', (
    tester,
  ) async {
    await launch(tester);
    await openMenu(tester);
    await tester.tap(row('Folders'));
    await tester.pumpAndSettle();
    expect(currentTab(tester), 1);
    await openMenu(tester);
    expect(tester.widget<ListTile>(row('Folders')).selected, isTrue);
    expect(tester.widget<ListTile>(row('Videos')).selected, isFalse);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(Drawer), findsNothing);
    expect(currentTab(tester), 1);
  });

  testWidgets('Opening a short drawer reveals the active bottom tab', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(640, 320);
    addTearDown(tester.view.reset);
    await launch(tester);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await openMenu(tester);
    expect(row('Settings').hitTestable(), findsOneWidget);
    expect(tester.widget<ListTile>(row('Settings')).selected, isTrue);
    await tester.tap(row('Settings'));
    await tester.pumpAndSettle();
    expect(currentTab(tester), 2);
    expect(find.byType(Drawer), findsNothing);
  });
}
