import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'database.g.dart';

/// Table clé/valeur pour les préférences locales (thème, etc.).
class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DataClassName('Wallet')
class Wallets extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 50)();
  TextColumn get kind => text()();
  IntColumn get initialBalanceCents =>
      integer().withDefault(const Constant(0))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('Category')
class Categories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 50)();
  TextColumn get kind => text()();
  TextColumn get icon => text().nullable()();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  TextColumn get budgetGroup => text().withDefault(const Constant('needs'))();
  IntColumn get weightPercent => integer().withDefault(const Constant(0))();
}

@DataClassName('MoneyTransaction')
class Transactions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get type => text()();
  IntColumn get amountCents => integer()();
  IntColumn get walletId => integer().references(Wallets, #id)();
  IntColumn get toWalletId =>
      integer().nullable().references(Wallets, #id)();
  IntColumn get categoryId =>
      integer().nullable().references(Categories, #id)();
  TextColumn get name => text().nullable()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get date => dateTime()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class WalletBalance {
  const WalletBalance({
    required this.id,
    required this.name,
    required this.kind,
    required this.cents,
  });

  final int id;
  final String name;
  final String kind;
  final int cents;
}

class MonthSummary {
  const MonthSummary({required this.incomeCents, required this.expenseCents});

  final int incomeCents;
  final int expenseCents;

  int get netCents => incomeCents - expenseCents;
}

class TxItem {
  const TxItem({
    required this.tx,
    required this.walletName,
    this.toWalletName,
    this.category,
  });

  final MoneyTransaction tx;
  final String walletName;
  final String? toWalletName;
  final Category? category;
}

@DataClassName('SavingsGoal')
class SavingsGoals extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 80)();
  IntColumn get targetCents => integer()();
  DateTimeColumn get targetDate => dateTime().nullable()();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('SavingsEntry')
class SavingsEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get goalId => integer().references(SavingsGoals, #id)();
  IntColumn get amountCents => integer()();
  IntColumn get walletId => integer().nullable().references(Wallets, #id)();
  TextColumn get note => text().nullable()();
  DateTimeColumn get date => dateTime()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class SavingsGoalProgress {
  const SavingsGoalProgress({required this.goal, required this.savedCents});

  final SavingsGoal goal;
  final int savedCents;

  int get remainingCents => goal.targetCents - savedCents;

  double get ratio {
    if (goal.targetCents <= 0) return 0;
    return savedCents / goal.targetCents;
  }

  bool get isReached => savedCents >= goal.targetCents;
}

class SavingsEntryItem {
  const SavingsEntryItem({required this.entry, this.walletName});

  final SavingsEntry entry;
  final String? walletName;
}

class BudgetConfig {
  const BudgetConfig({
    required this.method,
    required this.needsPercent,
    required this.wantsPercent,
    required this.savingsPercent,
  });

  final String method;
  final int needsPercent;
  final int wantsPercent;
  final int savingsPercent;

  static const methods = <String, String>{
    '50_30_20': '50 / 30 / 20',
    '70_20_10': '70 / 20 / 10',
    '80_20': '80 / 20',
    'custom': 'Personnalisée',
    'none': 'Aucune',
  };

  bool get hasPercentages => method != 'none';

  int get effectiveNeedsPercent {
    switch (method) {
      case '50_30_20':
        return 50;
      case '70_20_10':
        return 70;
      case '80_20':
        return 80;
      case 'custom':
        return needsPercent;
      default:
        return 0;
    }
  }

  int get effectiveWantsPercent {
    switch (method) {
      case '50_30_20':
        return 30;
      case '70_20_10':
        return 20;
      case '80_20':
        return 20;
      case 'custom':
        return wantsPercent;
      default:
        return 0;
    }
  }

  int get effectiveSavingsPercent {
    switch (method) {
      case '50_30_20':
        return 20;
      case '70_20_10':
        return 10;
      case '80_20':
        return 0;
      case 'custom':
        return savingsPercent;
      default:
        return 0;
    }
  }
}

@DataClassName('RecurringRule')
class RecurringRules extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withDefault(const Constant(''))();
  TextColumn get type => text()();
  IntColumn get amountCents => integer()();
  IntColumn get walletId => integer().references(Wallets, #id)();
  IntColumn get toWalletId => integer().nullable().references(Wallets, #id)();
  IntColumn get categoryId =>
      integer().nullable().references(Categories, #id)();
  TextColumn get note => text().nullable()();
  TextColumn get frequency => text()();
  DateTimeColumn get nextDate => dateTime()();
  BoolColumn get paused => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DriftDatabase(
  tables: [
    AppSettings,
    Wallets,
    Categories,
    Transactions,
    SavingsGoals,
    SavingsEntries,
    RecurringRules,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'dinari'));

  /// Base en mémoire pour les tests.
  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 8;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _seedDefaults();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(wallets);
            await m.createTable(categories);
            await m.createTable(transactions);
            await _seedDefaults();
          }
          if (from < 3) {
            // Suppression du portefeuille « Mobile money » des valeurs par défaut.
            await customStatement(
              'UPDATE wallets SET archived = 1 WHERE kind = \'mobile\' AND '
              '(id IN (SELECT wallet_id FROM transactions) OR '
              'id IN (SELECT to_wallet_id FROM transactions WHERE to_wallet_id IS NOT NULL))',
            );
            await customStatement(
              "DELETE FROM wallets WHERE kind = 'mobile'",
            );
          }
          if (from < 4) {
            await m.createTable(savingsGoals);
            await m.createTable(savingsEntries);
          }
          if (from < 5) {
            await m.createTable(recurringRules);
          }
          if (from < 6) {
            await m.addColumn(recurringRules, recurringRules.name);
          }
          if (from < 7) {
            await m.addColumn(transactions, transactions.name);
          }
          if (from < 8) {
            await m.addColumn(categories, categories.budgetGroup);
            await m.addColumn(categories, categories.weightPercent);
            await _applyDefaultBudgetGroups();
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  // ---------------------------------------------------------------- settings

  Future<String?> readSetting(String key) async {
    final row = await (select(appSettings)..where((t) => t.key.equals(key)))
        .getSingleOrNull();
    return row?.value;
  }

  Future<void> writeSetting(String key, String value) {
    return into(appSettings).insertOnConflictUpdate(
      AppSettingsCompanion.insert(key: key, value: value),
    );
  }

  // ----------------------------------------------------------------- wallets

  Stream<List<Wallet>> watchWallets() {
    return (select(wallets)
          ..where((t) => t.archived.equals(false))
          ..orderBy([
            (t) => OrderingTerm.asc(t.sortOrder),
            (t) => OrderingTerm.asc(t.id),
          ]))
        .watch();
  }

  Stream<List<WalletBalance>> watchWalletBalances() {
    return customSelect(
      '''
      SELECT w.id AS id,
             w.name AS name,
             w.kind AS kind,
             w.initial_balance_cents
             + COALESCE((
                 SELECT SUM(
                   CASE
                     WHEN t.type = 'income' THEN t.amount_cents
                     WHEN t.type = 'expense' THEN -t.amount_cents
                     WHEN t.type = 'transfer' AND t.wallet_id = w.id THEN -t.amount_cents
                     WHEN t.type = 'transfer' AND t.to_wallet_id = w.id THEN t.amount_cents
                     ELSE 0
                   END)
                 FROM transactions t
                 WHERE t.wallet_id = w.id OR t.to_wallet_id = w.id
               ), 0)
             - COALESCE((
                 SELECT SUM(s.amount_cents)
                 FROM savings_entries s
                 WHERE s.wallet_id = w.id
               ), 0) AS balance
      FROM wallets w
      WHERE w.archived = 0
      ORDER BY w.sort_order, w.id
      ''',
      readsFrom: {wallets, transactions, savingsEntries},
    ).watch().map(
          (rows) => rows
              .map(
                (r) => WalletBalance(
                  id: r.read<int>('id'),
                  name: r.read<String>('name'),
                  kind: r.read<String>('kind'),
                  cents: r.read<int>('balance'),
                ),
              )
              .toList(),
        );
  }

  Future<int> addWallet({
    required String name,
    required String kind,
    int initialBalanceCents = 0,
  }) {
    return into(wallets).insert(
      WalletsCompanion.insert(
        name: name,
        kind: kind,
        initialBalanceCents: Value(initialBalanceCents),
      ),
    );
  }

  Future<void> updateWallet(Wallet wallet) async {
    await update(wallets).replace(wallet);
  }

  Future<void> updateWalletInfo({
    required int id,
    required String name,
    required String kind,
  }) {
    return (update(wallets)..where((t) => t.id.equals(id))).write(
      WalletsCompanion(name: Value(name), kind: Value(kind)),
    );
  }

  Future<void> deleteWallet(int id) async {
    final used = await (select(transactions)
          ..where((t) => t.walletId.equals(id) | t.toWalletId.equals(id)))
        .get();
    if (used.isNotEmpty) {
      throw StateError(
        'Ce portefeuille contient des opérations et ne peut pas être supprimé.',
      );
    }
    await (delete(wallets)..where((t) => t.id.equals(id))).go();
  }

  // -------------------------------------------------------------- categories

  Stream<List<Category>> watchCategories({String? kind}) {
    final query = select(categories)
      ..orderBy([
        (t) => OrderingTerm.asc(t.sortOrder),
        (t) => OrderingTerm.asc(t.id),
      ]);
    if (kind != null) {
      query.where((t) => t.kind.equals(kind));
    }
    return query.watch();
  }

  Future<int> addCategory({
    required String name,
    required String kind,
    String? icon,
  }) {
    return into(categories).insert(
      CategoriesCompanion.insert(name: name, kind: kind, icon: Value(icon)),
    );
  }

  Future<void> updateCategory(Category category) async {
    await update(categories).replace(category);
  }

  Future<void> deleteCategory(int id) async {
    final used = await (select(transactions)
          ..where((t) => t.categoryId.equals(id)))
        .get();
    if (used.isNotEmpty) {
      throw StateError(
        'Cette catégorie est utilisée par des opérations.',
      );
    }
    await (delete(categories)..where((t) => t.id.equals(id))).go();
  }

  // ------------------------------------------------------------ transactions

  Stream<List<TxItem>> watchTransactions({required DateTime month}) {
    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 1);
    final toWallet = alias(wallets, 'to_wallet');
    final query = select(transactions).join([
      innerJoin(wallets, wallets.id.equalsExp(transactions.walletId)),
      leftOuterJoin(toWallet, toWallet.id.equalsExp(transactions.toWalletId)),
      leftOuterJoin(categories, categories.id.equalsExp(transactions.categoryId)),
    ])
      ..where(transactions.date.isBiggerOrEqualValue(start) &
          transactions.date.isSmallerThanValue(end))
      ..orderBy([
        OrderingTerm.desc(transactions.date),
        OrderingTerm.desc(transactions.id),
      ]);
    return query.watch().map(
          (rows) => rows
              .map(
                (row) => TxItem(
                  tx: row.readTable(transactions),
                  walletName: row.readTable(wallets).name,
                  toWalletName: row.readTableOrNull(toWallet)?.name,
                  category: row.readTableOrNull(categories),
                ),
              )
              .toList(),
        );
  }

  Stream<MonthSummary> watchMonthSummary(DateTime month) {
    return watchTransactions(month: month).map((items) {
      var income = 0;
      var expense = 0;
      for (final item in items) {
        if (item.tx.type == 'income') income += item.tx.amountCents;
        if (item.tx.type == 'expense') expense += item.tx.amountCents;
      }
      return MonthSummary(incomeCents: income, expenseCents: expense);
    });
  }

  Stream<List<TxItem>> watchRecentTransactions({int limit = 5}) {
    final toWallet = alias(wallets, 'to_wallet');
    final query = select(transactions).join([
      innerJoin(wallets, wallets.id.equalsExp(transactions.walletId)),
      leftOuterJoin(toWallet, toWallet.id.equalsExp(transactions.toWalletId)),
      leftOuterJoin(categories, categories.id.equalsExp(transactions.categoryId)),
    ])
      ..orderBy([
        OrderingTerm.desc(transactions.date),
        OrderingTerm.desc(transactions.id),
      ])
      ..limit(limit);
    return query.watch().map(
          (rows) => rows
              .map(
                (row) => TxItem(
                  tx: row.readTable(transactions),
                  walletName: row.readTable(wallets).name,
                  toWalletName: row.readTableOrNull(toWallet)?.name,
                  category: row.readTableOrNull(categories),
                ),
              )
              .toList(),
        );
  }

  Future<int> addTransaction({
    required String type,
    required int amountCents,
    required int walletId,
    int? toWalletId,
    int? categoryId,
    String? name,
    String? note,
    required DateTime date,
  }) {
    return into(transactions).insert(
      TransactionsCompanion.insert(
        type: type,
        amountCents: amountCents,
        walletId: walletId,
        toWalletId: Value(toWalletId),
        categoryId: Value(categoryId),
        name: Value(name),
        note: Value(note),
        date: date,
      ),
    );
  }

  Future<void> updateTransaction(MoneyTransaction tx) async {
    await update(transactions).replace(tx);
  }

  Future<void> deleteTransaction(int id) async {
    await (delete(transactions)..where((t) => t.id.equals(id))).go();
  }

  // ------------------------------------------------------------------ savings

  Stream<List<SavingsGoalProgress>> watchSavingsGoals() {
    final savedExpr = savingsEntries.amountCents.sum();
    final query = select(savingsGoals).join([
      leftOuterJoin(
        savingsEntries,
        savingsEntries.goalId.equalsExp(savingsGoals.id),
      ),
    ])
      ..addColumns([savedExpr])
      ..where(savingsGoals.archived.equals(false))
      ..groupBy([savingsGoals.id])
      ..orderBy([OrderingTerm.asc(savingsGoals.createdAt)]);
    return query.watch().map(
          (rows) => rows
              .map(
                (row) => SavingsGoalProgress(
                  goal: row.readTable(savingsGoals),
                  savedCents: row.read(savedExpr) ?? 0,
                ),
              )
              .toList(),
        );
  }

  Stream<int> watchSavingsTotalCents() {
    return customSelect(
      'SELECT COALESCE(SUM(amount_cents), 0) AS total FROM savings_entries',
      readsFrom: {savingsEntries},
    ).watchSingle().map((row) => row.read<int>('total'));
  }

  Stream<List<SavingsEntryItem>> watchSavingsEntries(int goalId) {
    final query = select(savingsEntries).join([
      leftOuterJoin(wallets, wallets.id.equalsExp(savingsEntries.walletId)),
    ])
      ..where(savingsEntries.goalId.equals(goalId))
      ..orderBy([
        OrderingTerm.desc(savingsEntries.date),
        OrderingTerm.desc(savingsEntries.id),
      ]);
    return query.watch().map(
          (rows) => rows
              .map(
                (row) => SavingsEntryItem(
                  entry: row.readTable(savingsEntries),
                  walletName: row.readTableOrNull(wallets)?.name,
                ),
              )
              .toList(),
        );
  }

  Future<int> addSavingsGoal({
    required String name,
    required int targetCents,
    DateTime? targetDate,
  }) {
    return into(savingsGoals).insert(
      SavingsGoalsCompanion.insert(
        name: name,
        targetCents: targetCents,
        targetDate: Value(targetDate),
      ),
    );
  }

  Future<void> updateSavingsGoal(SavingsGoal goal) async {
    await update(savingsGoals).replace(goal);
  }

  Future<void> deleteSavingsGoal(int id) async {
    await (delete(savingsEntries)..where((t) => t.goalId.equals(id))).go();
    await (delete(savingsGoals)..where((t) => t.id.equals(id))).go();
  }

  Future<int> addSavingsEntry({
    required int goalId,
    required int amountCents,
    int? walletId,
    String? note,
    required DateTime date,
  }) {
    return into(savingsEntries).insert(
      SavingsEntriesCompanion.insert(
        goalId: goalId,
        amountCents: amountCents,
        walletId: Value(walletId),
        note: Value(note),
        date: date,
      ),
    );
  }

  Future<void> deleteSavingsEntry(int id) async {
    await (delete(savingsEntries)..where((t) => t.id.equals(id))).go();
  }

  // ---------------------------------------------------------------- recurring

  Stream<List<RecurringRule>> watchRecurringRules() {
    return (select(recurringRules)
          ..orderBy([
            (t) => OrderingTerm.asc(t.paused),
            (t) => OrderingTerm.asc(t.nextDate),
          ]))
        .watch();
  }

  Future<int> addRecurringRule({
    required String name,
    required String type,
    required int amountCents,
    required int walletId,
    int? toWalletId,
    int? categoryId,
    String? note,
    required String frequency,
    required DateTime nextDate,
  }) {
    return into(recurringRules).insert(
      RecurringRulesCompanion.insert(
        name: Value(name),
        type: type,
        amountCents: amountCents,
        walletId: walletId,
        toWalletId: Value(toWalletId),
        categoryId: Value(categoryId),
        note: Value(note),
        frequency: frequency,
        nextDate: nextDate,
      ),
    );
  }

  Future<void> updateRecurringRule(RecurringRule rule) async {
    await update(recurringRules).replace(rule);
  }

  Future<void> setRecurringPaused(int id, bool paused) {
    return (update(recurringRules)..where((t) => t.id.equals(id))).write(
      RecurringRulesCompanion(paused: Value(paused)),
    );
  }

  Future<void> deleteRecurringRule(int id) async {
    await (delete(recurringRules)..where((t) => t.id.equals(id))).go();
  }

  /// Crée les opérations dues et avance la prochaine échéance de chaque règle.
  Future<int> generateDueTransactions({DateTime? now}) async {
    final reference = now ?? DateTime.now();
    final endOfDay = DateTime(
      reference.year,
      reference.month,
      reference.day,
      23,
      59,
      59,
    );
    final rules = await (select(recurringRules)
          ..where((t) =>
              t.paused.equals(false) &
              t.nextDate.isSmallerOrEqualValue(endOfDay)))
        .get();
    if (rules.isEmpty) return 0;
    var created = 0;
    await transaction(() async {
      for (final rule in rules) {
        var next = rule.nextDate;
        var guard = 0;
        while (!next.isAfter(endOfDay) && guard < 400) {
          guard++;
          await into(transactions).insert(
            TransactionsCompanion.insert(
              type: rule.type,
              amountCents: rule.amountCents,
              walletId: rule.walletId,
              toWalletId: Value(rule.toWalletId),
              categoryId: Value(rule.categoryId),
              name: Value(rule.name.isEmpty ? null : rule.name),
              note: Value(rule.note),
              date: DateTime(next.year, next.month, next.day, 12),
            ),
          );
          created++;
          next = advanceDate(next, rule.frequency);
        }
        await (update(recurringRules)..where((t) => t.id.equals(rule.id)))
            .write(RecurringRulesCompanion(nextDate: Value(next)));
      }
    });
    return created;
  }

  static DateTime advanceDate(DateTime date, String frequency) {
    switch (frequency) {
      case 'daily':
        return DateTime(date.year, date.month, date.day + 1);
      case 'weekly':
        return DateTime(date.year, date.month, date.day + 7);
      case 'yearly':
        final year = date.year + 1;
        return DateTime(year, date.month, _clampDay(year, date.month, date.day));
      case 'monthly':
      default:
        final year = date.year + (date.month ~/ 12);
        final month = date.month % 12 + 1;
        return DateTime(year, month, _clampDay(year, month, date.day));
    }
  }

  static int _clampDay(int year, int month, int day) {
    final days = DateTime(year, month + 1, 0).day;
    return day > days ? days : day;
  }

  // ------------------------------------------------------------------ budgets

  Future<BudgetConfig> loadBudgetConfig() async {
    final method = await readSetting('budgetMethod') ?? 'none';
    final needs = int.tryParse(await readSetting('budgetNeeds') ?? '') ?? 50;
    final wants = int.tryParse(await readSetting('budgetWants') ?? '') ?? 30;
    final savings =
        int.tryParse(await readSetting('budgetSavings') ?? '') ?? 20;
    return BudgetConfig(
      method: method,
      needsPercent: needs,
      wantsPercent: wants,
      savingsPercent: savings,
    );
  }

  Future<void> saveBudgetMethod({
    required String method,
    int? needs,
    int? wants,
    int? savings,
  }) async {
    await writeSetting('budgetMethod', method);
    if (needs != null) await writeSetting('budgetNeeds', '$needs');
    if (wants != null) await writeSetting('budgetWants', '$wants');
    if (savings != null) await writeSetting('budgetSavings', '$savings');
  }

  Future<void> saveCategoryBudgetConfig(Iterable<Category> items) async {
    await batch((b) {
      for (final item in items) {
        b.update(
          categories,
          CategoriesCompanion(
            budgetGroup: Value(item.budgetGroup),
            weightPercent: Value(item.weightPercent),
          ),
          where: (t) => t.id.equals(item.id),
        );
      }
    });
  }

  // -------------------------------------------------------------------- seed

  Future<void> _seedDefaults() async {
    await batch((b) {
      b.insertAll(wallets, [
        WalletsCompanion.insert(name: 'Espèces', kind: 'cash', sortOrder: const Value(0)),
        WalletsCompanion.insert(name: 'Banque', kind: 'bank', sortOrder: const Value(1)),
      ]);
      b.insertAll(categories, [
        ..._expenseSeed.map(
          (c) => CategoriesCompanion.insert(
            name: c.$1,
            kind: 'expense',
            icon: Value(c.$2),
            isDefault: const Value(true),
            budgetGroup: Value(c.$3),
            weightPercent: Value(c.$4),
          ),
        ),
        ..._incomeSeed.map(
          (c) => CategoriesCompanion.insert(
            name: c.$1,
            kind: 'income',
            icon: Value(c.$2),
            isDefault: const Value(true),
            budgetGroup: const Value('needs'),
            weightPercent: const Value(0),
          ),
        ),
      ]);
    });
  }

  /// Applique les groupes et poids par défaut aux catégories existantes.
  Future<void> _applyDefaultBudgetGroups() async {
    for (final entry in _expenseSeed) {
      await (update(categories)
            ..where(
              (t) => t.name.equals(entry.$1) & t.isDefault.equals(true),
            ))
          .write(
        CategoriesCompanion(
          budgetGroup: Value(entry.$3),
          weightPercent: Value(entry.$4),
        ),
      );
    }
  }

  static const List<(String, String, String, int)> _expenseSeed = [
    ('Alimentation', 'food', 'needs', 25),
    ('Transport', 'transport', 'needs', 10),
    ('Logement', 'home', 'needs', 20),
    ('Factures', 'receipt', 'needs', 15),
    ('Santé', 'health', 'needs', 10),
    ('Éducation', 'school', 'needs', 10),
    ('Famille', 'family', 'needs', 10),
    ('Loisirs', 'leisure', 'wants', 50),
    ('Habillement', 'shopping', 'wants', 30),
    ('Autres', 'other', 'wants', 20),
  ];

  static const List<(String, String)> _incomeSeed = [
    ('Salaire', 'salary'),
    ('Prime', 'bonus'),
    ('Vente', 'sale'),
    ('Aide', 'aid'),
    ('Autres', 'other'),
  ];
}
