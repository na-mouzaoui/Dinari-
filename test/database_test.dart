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
}
