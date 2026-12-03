import 'package:dinari/core/widgets/animated_amount.dart';
import 'package:dinari/core/widgets/reveal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

double _firstOpacity(WidgetTester tester, String text) => tester
    .widget<Opacity>(
      find.ancestor(of: find.text(text), matching: find.byType(Opacity)).first,
    )
    .opacity;

void main() {
  testWidgets('Reveal anime même quand le système désactive les animations',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: Scaffold(body: Reveal(child: Text('ok'))),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 40));
    expect(_firstOpacity(tester, 'ok'), lessThan(1));

    await tester.pumpAndSettle();
    expect(_firstOpacity(tester, 'ok'), 1);
  });

  testWidgets('AnimatedAmount compte même quand le système désactive les animations',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: Scaffold(body: AnimatedAmount(cents: 125000, count: true)),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 60));
    expect(find.text('1\u202F250,00 DA'), findsNothing);

    await tester.pumpAndSettle();
    expect(find.text('1\u202F250,00 DA'), findsOneWidget);
  });

  testWidgets('AnimatedAmount sans count affiche la valeur immédiatement',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: AnimatedAmount(cents: 125000, count: false)),
      ),
    );
    expect(find.text('1\u202F250,00 DA'), findsOneWidget);
  });
}
