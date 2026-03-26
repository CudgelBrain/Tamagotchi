import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:welp_toy_tamagocchi/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('home screen shows lcd shell and hardware controls', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump();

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
    await tester.pumpWidget(const MyApp());
    await tester.pump();

    expect(find.text('HUNGER 2/4'), findsOneWidget);
    expect(find.text('HAPPY 2/4'), findsOneWidget);

    await tester.tap(find.byKey(const Key('button_b')));
    await tester.pump();

    expect(find.text('HUNGER 3/4'), findsOneWidget);
    expect(find.text('HAPPY 3/4'), findsOneWidget);
  });

  testWidgets('button C advances the command selection', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump();

    await tester.tap(find.byKey(const Key('button_c')));
    await tester.pump();

    expect(find.text('CMD: LIGHT'), findsOneWidget);
  });
}
