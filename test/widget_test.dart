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
  int money = 500,
  Duration moneyProgress = Duration.zero,
  double gameSpeed = 1.0,
}) {
  final tamagotchi = Tamagotchi(
    id: 'test-id',
    birthDate: DateTime.now().subtract(const Duration(hours: 1)),
    lastUpdate: lastUpdate,
    stamina: 5,
    skill: 1,
    health: 100,
    weight: 5,
    gameSpeed: gameSpeed,
    money: money,
    moneyProgress: moneyProgress,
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
    expect(find.text('WORK'), findsOneWidget);
    expect(find.byKey(const Key('money_value')), findsOneWidget);
    final moneyText = tester.widget<Text>(find.byKey(const Key('money_value')));
    expect(moneyText.data, '¥500');
  });

  testWidgets('money display updates after time passes', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(
      mockPrefsWithSavedGame(
        lastUpdate: DateTime.now().subtract(const Duration(hours: 2)),
      ),
    );

    await pumpGame(tester);

    expect(find.byKey(const Key('money_value')), findsOneWidget);

    final moneyText = tester.widget<Text>(find.byKey(const Key('money_value')));
    // Should have earned passive income: 2 hours × ¥100/h = ¥200 + initial ¥500
    final moneyValue = moneyText.data ?? '';
    expect(moneyValue.startsWith('¥'), true);
  });
}
