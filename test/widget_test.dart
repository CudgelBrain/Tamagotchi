import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:welp_toy_tamagocchi/main.dart';

Future<void> pumpGame(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(420, 900));
  addTearDown(() async {
    await tester.binding.setSurfaceSize(null);
  });

  await tester.pumpWidget(const MyApp());
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('home screen shows lcd shell and hardware controls', (
    WidgetTester tester,
  ) async {
    await pumpGame(tester);

    expect(find.text('TAMAGOTCHI'), findsOneWidget);
    expect(find.byKey(const Key('lcd_screen')), findsOneWidget);
    expect(find.byKey(const Key('command_bar')), findsOneWidget);
    expect(find.byKey(const Key('button_a')), findsOneWidget);
    expect(find.byKey(const Key('button_b')), findsOneWidget);
    expect(find.byKey(const Key('button_c')), findsOneWidget);
    expect(find.text('CMD: FOOD'), findsOneWidget);
  });

  testWidgets('button B executes the selected food command', (
    WidgetTester tester,
  ) async {
    await pumpGame(tester);

    expect(find.text('HUNGER 2/4'), findsOneWidget);
    expect(find.text('HAPPY 2/4'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('button_b')));
    await tester.tap(find.byKey(const Key('button_b')));
    await tester.pump();

    expect(find.text('HUNGER 3/4'), findsOneWidget);
    expect(find.text('HAPPY 3/4'), findsOneWidget);
  });

  testWidgets('button C advances the command selection', (
    WidgetTester tester,
  ) async {
    await pumpGame(tester);

    await tester.ensureVisible(find.byKey(const Key('button_c')));
    await tester.tap(find.byKey(const Key('button_c')));
    await tester.pump();

    expect(find.text('CMD: LIGHT'), findsOneWidget);
  });

  testWidgets('toilet command clears visible mess', (
    WidgetTester tester,
  ) async {
    await pumpGame(tester);

    expect(find.text('MESS x0'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.pump();

    expect(find.text('MESS x1'), findsOneWidget);

    for (var i = 0; i < 4; i++) {
      await tester.ensureVisible(find.byKey(const Key('button_c')));
      await tester.tap(find.byKey(const Key('button_c')));
      await tester.pump();
    }

    expect(find.text('CMD: TOILET'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('button_b')));
    await tester.tap(find.byKey(const Key('button_b')));
    await tester.pump();

    expect(find.text('MESS x0'), findsOneWidget);
  });
}
