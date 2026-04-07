import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:welp_toy_tamagocchi/data/models/tamagotchi.dart';
import 'package:welp_toy_tamagocchi/main.dart';

Future<void> pumpGame(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(420, 900));
  addTearDown(() async {
    await tester.binding.setSurfaceSize(null);
  });

  await tester.pumpWidget(const ProviderScope(child: MyApp()));
  await tester.pumpAndSettle();
}

Future<void> startNewGame(WidgetTester tester) async {
  await tester.tap(find.text('Start New Game'));
  await tester.pumpAndSettle();
}

Map<String, Object> mockPrefsWithSavedGame({
  required DateTime lastUpdate,
  int points = 0,
  Duration pointProgress = Duration.zero,
  double gameSpeed = 1.0,
}) {
  final tamagotchi = Tamagotchi(
    id: 'test-id',
    birthDate: DateTime.now().subtract(const Duration(hours: 1)),
    lastUpdate: lastUpdate,
    hunger: 5,
    happiness: 5,
    energy: 5,
    health: 100,
    weight: 5,
    gameSpeed: gameSpeed,
    points: points,
    pointProgress: pointProgress,
  );

  return {'language': 'en', 'tamagotchi_data': jsonEncode(tamagotchi.toJson())};
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({'language': 'en'});
  });

  testWidgets('game shell appears after starting a new game', (
    WidgetTester tester,
  ) async {
    await pumpGame(tester);

    expect(find.text('Start New Game'), findsOneWidget);

    await startNewGame(tester);

    expect(find.text('WELPCHI'), findsOneWidget);
    expect(find.byKey(const Key('lcd_screen')), findsOneWidget);
    expect(find.byKey(const Key('button_left')), findsOneWidget);
    expect(find.byKey(const Key('button_select')), findsOneWidget);
    expect(find.byKey(const Key('button_right')), findsOneWidget);
    expect(find.text('FOOD'), findsOneWidget);
    expect(find.byKey(const Key('points_value')), findsOneWidget);
    final pointsText = tester.widget<Text>(
      find.byKey(const Key('points_value')),
    );
    expect(pointsText.data, '0');
  });

  testWidgets('point costs are shown for command and food actions', (
    WidgetTester tester,
  ) async {
    await pumpGame(tester);
    await startNewGame(tester);

    await tester.tap(find.byKey(const Key('button_right')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('button_right')));
    await tester.pump();

    expect(find.text('PLAY'), findsOneWidget);
    expect(find.bySemanticsLabel('1PT'), findsOneWidget);

    await tester.tap(find.byKey(const Key('button_left')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('button_left')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('button_select')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('button_right')));
    await tester.pump();

    expect(find.text('RICE'), findsOneWidget);
    expect(find.bySemanticsLabel('3PT'), findsOneWidget);

    await tester.tap(find.byKey(const Key('button_right')));
    await tester.pump();

    expect(find.text('SNACK'), findsOneWidget);
    expect(find.bySemanticsLabel('2PT'), findsOneWidget);
  });

  testWidgets('points increase over real time', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(
      mockPrefsWithSavedGame(
        lastUpdate: DateTime.now().subtract(const Duration(seconds: 61)),
      ),
    );

    await pumpGame(tester);

    expect(find.byKey(const Key('points_value')), findsOneWidget);

    final pointsText = tester.widget<Text>(
      find.byKey(const Key('points_value')),
    );
    expect(pointsText.data, '1');
  });

  testWidgets('points increase with accelerated game speed', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(
      mockPrefsWithSavedGame(
        lastUpdate: DateTime.now().subtract(const Duration(seconds: 31)),
        gameSpeed: 2.0,
      ),
    );

    await pumpGame(tester);

    final pointsText = tester.widget<Text>(
      find.byKey(const Key('points_value')),
    );
    expect(pointsText.data, '1');
  });
}
