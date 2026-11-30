import 'package:dinari/app.dart';
import 'package:dinari/core/format/money.dart';
import 'package:dinari/core/theme/theme_controller.dart';
import 'package:dinari/data/database.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('formatCents formate les montants en dinars', () {
    expect(formatCents(0), '0,00 DA');
    expect(formatCents(125000), '1\u202F250,00 DA');
    expect(formatCents(123456750), '1\u202F234\u202F567,50 DA');
    expect(formatCents(-9990), '-99,90 DA');
  });

  test('parseAmountToCents accepte les formats usuels', () {
    expect(parseAmountToCents('1 234,56'), 123456);
    expect(parseAmountToCents('1234.5'), 123450);
    expect(parseAmountToCents('12'), 1200);
    expect(parseAmountToCents('abc'), isNull);
    expect(parseAmountToCents(''), isNull);
  });

  testWidgets('affiche le tableau de bord', (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final controller = ThemeController(db, ThemeMode.light);

    await tester.pumpWidget(
      DinariApp(database: db, themeController: controller),
    );
    await tester.pumpAndSettle();

    expect(find.text('Dinari'), findsOneWidget);
    expect(find.text('Solde total'), findsOneWidget);
    expect(find.text('Mes portefeuilles'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
    await db.close();
  });
}
