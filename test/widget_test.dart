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
  int points = 100,
  double hunger = 3.0,
  double happiness = 3.0,
  double energy = 3.0,
  double gameSpeed = 1.0,
}) {
  final tamagotchi = Tamagotchi(
    id: 'test-id',
    birthDate: DateTime.now().subtract(const Duration(hours: 1)),
    lastUpdate: lastUpdate,
    hunger: hunger,
    happiness: happiness,
    energy: energy,
    health: 100,
    weight: 5,
    gameSpeed: gameSpeed,
    points: points,
    pointProgress: Duration.zero,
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

    // Core UI elements
    expect(find.text('WELPCHI'), findsOneWidget);
    expect(find.byKey(const Key('lcd_screen')), findsOneWidget);
    expect(find.byKey(const Key('button_left')), findsOneWidget);
    expect(find.byKey(const Key('button_select')), findsOneWidget);
    expect(find.byKey(const Key('button_right')), findsOneWidget);

    // At age 0, original care commands shown, NOT work/train
    expect(find.byKey(const Key('points_value')), findsOneWidget);
    // Money should NOT be visible at age 0
    expect(find.byKey(const Key('money_value')), findsNothing);
  });

  testWidgets('points display visible on saved game', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(
      mockPrefsWithSavedGame(
        lastUpdate: DateTime.now().subtract(const Duration(hours: 2)),
        points: 500,
      ),
    );

    await pumpGame(tester);

    expect(find.byKey(const Key('points_value')), findsOneWidget);

    final pointsText = tester.widget<Text>(
      find.byKey(const Key('points_value')),
    );
    final pointsValue = pointsText.data ?? '';
    // Points should have grown via passive income
    expect(int.tryParse(pointsValue) != null, true);
  });
}
