import 'package:material_ui/material_ui.dart';

import '../../core/budget_math.dart';
import '../../core/format/dates.dart';
import '../../core/format/money.dart';
import '../../core/labels.dart';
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
            icon: const Icon(Icons.tune),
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
                      icon: const Icon(Icons.chevron_left),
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
                      icon: const Icon(Icons.chevron_right),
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
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Revenus du mois',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  formatCents(income),
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _SummaryItem(
                        label: 'Alloué',
                        value: formatCents(allocated),
                      ),
                    ),
                    Expanded(
                      child: _SummaryItem(
                        label: 'Dépensé',
                        value: formatCents(spent),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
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
                leading: const Icon(Icons.savings_outlined),
                title: Text(
                  '${Labels.budgetGroups['savings'] ?? 'Épargne'} visée',
                ),
                subtitle: Text(
                  '${config.effectiveSavingsPercent} % des revenus',
                ),
                trailing: Text(
                  formatCents(
                    percentOfCents(income, config.effectiveSavingsPercent),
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
          Text(
            '${formatCents(allocated)} / ${formatCents(target)}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),
      for (final line in groupLines) _BudgetRow(line: line),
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
              Text(
                '${formatCents(line.spentCents)} / ${formatCents(line.plannedCents)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: ratio.clamp(0.0, 1.0),
              minHeight: 6,
              color: color,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({required this.label, required this.value});

  final String label;
  final String value;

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
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
