import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/budget_math.dart';
import '../../core/format/dates.dart';
import '../../core/labels.dart';
import '../../core/widgets/animated_amount.dart';
import '../../core/widgets/reveal.dart';
import '../../data/database.dart';
import 'budget_settings_page.dart';

class BudgetsPage extends StatefulWidget {
  const BudgetsPage({super.key, required this.database});

  final AppDatabase database;

  @override
  State<BudgetsPage> createState() => _BudgetsPageState();
}

class _BudgetsPageState extends State<BudgetsPage> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  late Future<_BudgetData> _future = _load();

  Future<_BudgetData> _load() async {
    final config = await widget.database.loadBudgetConfig();
    final categories =
        await widget.database.watchCategories(kind: 'expense').first;
    return _BudgetData(config: config, categories: categories);
  }

  void _shiftMonth(int delta) {
    setState(() => _month = DateTime(_month.year, _month.month + delta));
  }

  Future<void> _openSettings() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => BudgetSettingsPage(database: widget.database),
      ),
    );
    if (saved == true) {
      setState(() {
        _future = _load();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Budgets'),
        actions: [
          IconButton(
            tooltip: 'Méthode de budget',
            onPressed: _openSettings,
            icon: const Icon(LucideIcons.slidersHorizontal),
          ),
        ],
      ),
      body: FutureBuilder<_BudgetData>(
        future: _future,
        builder: (context, dataSnapshot) {
          if (!dataSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = dataSnapshot.data!;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => _shiftMonth(-1),
                      icon: const Icon(LucideIcons.chevronLeft),
                    ),
                    Expanded(
                      child: Text(
                        monthLabel(_month),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    IconButton(
                      onPressed: () => _shiftMonth(1),
                      icon: const Icon(LucideIcons.chevronRight),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: StreamBuilder<List<TxItem>>(
                  stream: widget.database.watchTransactions(month: _month),
                  builder: (context, txSnapshot) {
                    if (!txSnapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final items = txSnapshot.data!;
                    var income = 0;
                    var spent = 0;
                    final byCategory = <int, int>{};
                    for (final item in items) {
                      final tx = item.tx;
                      if (tx.type == 'income') income += tx.amountCents;
                      if (tx.type == 'expense') {
                        spent += tx.amountCents;
                        final categoryId = tx.categoryId;
                        if (categoryId != null) {
                          byCategory[categoryId] =
                              (byCategory[categoryId] ?? 0) + tx.amountCents;
                        }
                      }
                    }
                    return _buildContent(data, income, spent, byCategory);
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildContent(
    _BudgetData data,
    int income,
    int spent,
    Map<int, int> spentByCategory,
  ) {
    final theme = Theme.of(context);
    final config = data.config;
    final lines = <_BudgetLine>[];

    if (config.hasPercentages) {
      for (final group in Labels.budgetGroups.keys) {
        final target = percentOfCents(
          income,
          group == 'needs'
              ? config.effectiveNeedsPercent
              : config.effectiveWantsPercent,
        );
        for (final category in data.categories) {
          if (category.budgetGroup != group || category.weightPercent <= 0) {
            continue;
          }
          lines.add(
            _BudgetLine(
              category: category,
              plannedCents: percentOfCents(target, category.weightPercent),
              spentCents: spentByCategory[category.id] ?? 0,
              group: group,
              groupTargetCents: target,
            ),
          );
        }
      }
    }

    final allocated = lines.fold<int>(0, (sum, line) => sum + line.plannedCents);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        // Même mise en forme que « Total épargné » : pas de carte, un grand
        // montant et des chiffres secondaires discrets.
        Row(
          children: [
            Icon(
              LucideIcons.banknote,
              size: 16,
              color: theme.colorScheme.tertiary,
            ),
            const SizedBox(width: 6),
            Text(
              'Revenus du mois',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        AnimatedAmount(
          cents: income,
          count: true,
          style: TextStyle(
            fontSize: 34,
            height: 1.1,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _SummaryItem(
                label: 'Alloué',
                cents: allocated,
                color: theme.colorScheme.primary,
              ),
            ),
            Expanded(
              child: _SummaryItem(
                label: 'Dépensé',
                cents: spent,
                color: theme.colorScheme.error,
              ),
            ),
          ],
        ),
        if (config.method == 'none') ...[
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Aucune méthode choisie.',
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Choisis une méthode ou définis des montants par catégorie pour suivre tes budgets.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _openSettings,
                    child: const Text('Configurer'),
                  ),
                ],
              ),
            ),
          ),
        ],
        if (config.hasPercentages) ...[
          const SizedBox(height: 20),
          for (final group in Labels.budgetGroups.entries)
            ..._buildGroup(
              group.key,
              group.value,
              lines,
              income,
              config,
            ),
          if (config.effectiveSavingsPercent > 0) ...[
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(LucideIcons.piggyBank),
                title: Text(
                  '${Labels.budgetGroups['savings'] ?? 'Épargne'} visée',
                ),
                subtitle: Text(
                  '${config.effectiveSavingsPercent} % des revenus',
                ),
                trailing: AnimatedAmount(
                  cents: percentOfCents(
                    income,
                    config.effectiveSavingsPercent,
                  ),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ],
        if (lines.isEmpty && config.hasPercentages) ...[
          const SizedBox(height: 24),
          Text(
            'Aucun budget défini pour ce mois.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }

  List<Widget> _buildGroup(
    String key,
    String label,
    List<_BudgetLine> lines,
    int income,
    BudgetConfig config,
  ) {
    final theme = Theme.of(context);
    final groupLines = lines.where((line) => line.group == key).toList();
    if (groupLines.isEmpty) return const [];
    final target = groupLines.first.groupTargetCents;
    final allocated =
        groupLines.fold<int>(0, (sum, line) => sum + line.plannedCents);
    return [
      const SizedBox(height: 8),
      Row(
        children: [
          Expanded(
            child: Text(label, style: theme.textTheme.titleSmall),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedAmount(
                cents: allocated,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              Text(
                ' / ',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              AnimatedAmount(
                cents: target,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
      const SizedBox(height: 8),
      for (final (index, line) in groupLines.indexed)
        Reveal(index: index, child: _BudgetRow(line: line)),
    ];
  }
}

class _BudgetData {
  const _BudgetData({required this.config, required this.categories});

  final BudgetConfig config;
  final List<Category> categories;
}

class _BudgetLine {
  const _BudgetLine({
    required this.category,
    required this.plannedCents,
    required this.spentCents,
    required this.group,
    required this.groupTargetCents,
  });

  final Category category;
  final int plannedCents;
  final int spentCents;
  final String group;
  final int groupTargetCents;

  double get ratio => plannedCents <= 0 ? 0 : spentCents / plannedCents;
}

Color _stateColor(double ratio, ColorScheme scheme) {
  if (ratio >= 1) return scheme.error;
  if (ratio >= 0.8) return scheme.tertiary;
  return scheme.primary;
}

class _BudgetRow extends StatelessWidget {
  const _BudgetRow({required this.line});

  final _BudgetLine line;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ratio = line.ratio;
    final color = _stateColor(ratio, theme.colorScheme);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  line.category.name,
                  style: theme.textTheme.bodyMedium,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedAmount(
                    cents: line.spentCents,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    ' / ',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  AnimatedAmount(
                    cents: line.plannedCents,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          AnimatedProgress(
            value: ratio,
            // Le rouge est réservé aux montants dépensés : la barre reste
            // neutre quand le budget est dépassé.
            color: ratio >= 1 ? theme.colorScheme.onSurface : color,
            height: 6,
          ),
        ],
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({
    required this.label,
    required this.cents,
    this.color,
  });

  final String label;
  final int cents;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        AnimatedAmount(
          cents: cents,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: color ?? theme.colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}
