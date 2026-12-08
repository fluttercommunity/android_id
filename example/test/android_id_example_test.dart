// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:android_id_example/main.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const channel = MethodChannel('android_id');

  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (MethodCall methodCall) async => '42',
    );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
  });

  testWidgets('Gets and displays Android ID', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    // Verify that the Android ID returned by the plugin is displayed.
    expect(find.textContaining('42'), findsOneWidget);
  });

  testWidgets('Shows a registration error when the plugin is missing', (tester) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (_) async {
      throw MissingPluginException();
    });
    await tester.pumpWidget(const MyApp());
    final pending = _shownTexts(tester);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(_shownTexts(tester), isNot(equals(pending)));
  });
}

List<String?> _shownTexts(WidgetTester tester) => [
  for (final text in tester.widgetList<Text>(find.byType(Text))) text.data,
];
