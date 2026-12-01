import 'package:dinari/data/database.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.watchWallets().first;
  });

  tearDown(() => db.close());

  test('le seed crée 2 portefeuilles et 15 catégories', () async {
    final wallets = await db.watchWallets().first;
    final categories = await db.watchCategories().first;
    expect(wallets.length, 2);
    expect(categories.length, 15);
    expect(categories.where((c) => c.kind == 'expense').length, 10);
    expect(categories.where((c) => c.kind == 'income').length, 5);
  });

  test('une dépense réduit le solde du portefeuille', () async {
    final wallets = await db.watchWallets().first;
    final cash = wallets.firstWhere((w) => w.name == 'Espèces');
    await db.addTransaction(
      type: 'expense',
      amountCents: 2500,
      walletId: cash.id,
      date: DateTime.now(),
    );
    final balances = await db.watchWalletBalances().first;
    final balance = balances.firstWhere((b) => b.id == cash.id);
    expect(balance.cents, -2500);
  });

  test('un virement déplace le solde entre deux portefeuilles', () async {
    final wallets = await db.watchWallets().first;
    final cash = wallets.firstWhere((w) => w.kind == 'cash');
    final bank = wallets.firstWhere((w) => w.kind == 'bank');
    await db.addTransaction(
      type: 'transfer',
      amountCents: 10000,
      walletId: cash.id,
      toWalletId: bank.id,
      date: DateTime.now(),
    );
    final balances = await db.watchWalletBalances().first;
    expect(balances.firstWhere((b) => b.id == cash.id).cents, -10000);
    expect(balances.firstWhere((b) => b.id == bank.id).cents, 10000);
  });

  test('un portefeuille utilisé ne peut pas être supprimé', () async {
    final wallets = await db.watchWallets().first;
    final cash = wallets.first;
    await db.addTransaction(
      type: 'income',
      amountCents: 1000,
      walletId: cash.id,
      date: DateTime.now(),
    );
    expect(() => db.deleteWallet(cash.id), throwsStateError);
  });

  test('le résumé du mois ignore les virements', () async {
    final wallets = await db.watchWallets().first;
    final cash = wallets[0];
    final bank = wallets[1];
    final now = DateTime.now();
    await db.addTransaction(
      type: 'income',
      amountCents: 50000,
      walletId: cash.id,
      date: now,
    );
    await db.addTransaction(
      type: 'expense',
      amountCents: 20000,
      walletId: cash.id,
      date: now,
    );
    await db.addTransaction(
      type: 'transfer',
      amountCents: 5000,
      walletId: cash.id,
      toWalletId: bank.id,
      date: now,
    );
    final summary = await db.watchMonthSummary(now).first;
    expect(summary.incomeCents, 50000);
    expect(summary.expenseCents, 20000);
    expect(summary.netCents, 30000);
  });

  test('un versement d\'épargne réduit le solde et fait progresser l\'objectif',
      () async {
    final wallets = await db.watchWallets().first;
    final cash = wallets.firstWhere((w) => w.kind == 'cash');
    final goalId = await db.addSavingsGoal(
      name: 'Voyage',
      targetCents: 100000,
    );
    await db.addSavingsEntry(
      goalId: goalId,
      amountCents: 25000,
      walletId: cash.id,
      date: DateTime.now(),
    );

    final balances = await db.watchWalletBalances().first;
    expect(balances.firstWhere((b) => b.id == cash.id).cents, -25000);

    final goals = await db.watchSavingsGoals().first;
    final progress = goals.firstWhere((g) => g.goal.id == goalId);
    expect(progress.savedCents, 25000);
    expect(progress.remainingCents, 75000);
    expect(progress.isReached, isFalse);

    final total = await db.watchSavingsTotalCents().first;
    expect(total, 25000);
  });

  test('un retrait d\'épargne rend l\'argent au portefeuille', () async {
    final wallets = await db.watchWallets().first;
    final cash = wallets.firstWhere((w) => w.kind == 'cash');
    final goalId = await db.addSavingsGoal(name: 'Fonds', targetCents: 50000);
    await db.addSavingsEntry(
      goalId: goalId,
      amountCents: 10000,
      walletId: cash.id,
      date: DateTime.now(),
    );
    await db.addSavingsEntry(
      goalId: goalId,
      amountCents: -4000,
      walletId: cash.id,
      date: DateTime.now(),
    );

    final balances = await db.watchWalletBalances().first;
    expect(balances.firstWhere((b) => b.id == cash.id).cents, -6000);

    final goals = await db.watchSavingsGoals().first;
    expect(goals.firstWhere((g) => g.goal.id == goalId).savedCents, 6000);
  });

  test('supprimer un objectif supprime ses versements', () async {
    final goalId = await db.addSavingsGoal(name: 'Test', targetCents: 1000);
    await db.addSavingsEntry(
      goalId: goalId,
      amountCents: 1000,
      date: DateTime.now(),
    );
    await db.deleteSavingsGoal(goalId);
    final goals = await db.watchSavingsGoals().first;
    expect(goals, isEmpty);
    final total = await db.watchSavingsTotalCents().first;
    expect(total, 0);
  });

  test('les règles récurrentes génèrent les échéances dues', () async {
    final wallets = await db.watchWallets().first;
    final cash = wallets.firstWhere((w) => w.kind == 'cash');
    await db.addRecurringRule(
      name: 'Loyer',
      type: 'expense',
      amountCents: 30000,
      walletId: cash.id,
      frequency: 'monthly',
      nextDate: DateTime(2026, 1, 31, 12),
    );

    final created =
        await db.generateDueTransactions(now: DateTime(2026, 2, 15));
    expect(created, 1);

    final rules = await db.watchRecurringRules().first;
    expect(rules.single.nextDate, DateTime(2026, 2, 28));

    final items =
        await db.watchTransactions(month: DateTime(2026, 1)).first;
    expect(items.length, 1);
    expect(items.single.tx.amountCents, 30000);
    expect(items.single.tx.name, 'Loyer');

    final again =
        await db.generateDueTransactions(now: DateTime(2026, 2, 15));
    expect(again, 0);
  });

  test('une règle en pause ne génère rien', () async {
    final wallets = await db.watchWallets().first;
    final id = await db.addRecurringRule(
      name: 'Salaire',
      type: 'income',
      amountCents: 50000,
      walletId: wallets.first.id,
      frequency: 'weekly',
      nextDate: DateTime(2026, 1, 1, 12),
    );
    await db.setRecurringPaused(id, true);
    final created =
        await db.generateDueTransactions(now: DateTime(2026, 3, 1));
    expect(created, 0);
  });

  test('les catégories par défaut ont des parts qui font 100 %', () async {
    final categories = await db.watchCategories(kind: 'expense').first;
    int sumOf(String group) => categories
        .where((c) => c.budgetGroup == group)
        .fold<int>(0, (sum, c) => sum + c.weightPercent);
    expect(sumOf('needs'), 100);
    expect(sumOf('wants'), 100);
  });

  test('la méthode de budget est persistée', () async {
    await db.saveBudgetMethod(
      method: '50_30_20',
      needs: 50,
      wants: 30,
      savings: 20,
    );
    final config = await db.loadBudgetConfig();
    expect(config.method, '50_30_20');
    expect(config.effectiveNeedsPercent, 50);
    expect(config.effectiveSavingsPercent, 20);
  });

  test('la configuration des groupes et parts est persistée', () async {
    final categories = await db.watchCategories(kind: 'expense').first;
    final updated = categories
        .map(
          (c) => c.copyWith(
            budgetGroup: 'wants',
            weightPercent: c.budgetGroup == 'wants' ? 10 : 0,
          ),
        )
        .toList();
    await db.saveCategoryBudgetConfig(updated);
    final reloaded = await db.watchCategories(kind: 'expense').first;
    expect(reloaded.every((c) => c.budgetGroup == 'wants'), isTrue);
  });
}
