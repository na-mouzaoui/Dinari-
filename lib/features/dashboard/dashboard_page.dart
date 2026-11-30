import 'package:material_ui/material_ui.dart';

import '../../core/format/money.dart';
import '../../core/labels.dart';
import '../../core/widgets/tx_tile.dart';
import '../../data/database.dart';
import '../transactions/add_transaction_page.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({
    super.key,
    required this.database,
    required this.onOpenTransactions,
    required this.onOpenSavings,
  });

  final AppDatabase database;
  final VoidCallback onOpenTransactions;
  final VoidCallback onOpenSavings;

  Future<void> _add(BuildContext context) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AddTransactionPage(database: database),
      ),
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Opération enregistrée')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Dinari')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _add(context),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<List<WalletBalance>>(
        stream: database.watchWalletBalances(),
        builder: (context, balancesSnapshot) {
          final balances = balancesSnapshot.data ?? const <WalletBalance>[];
          final total =
              balances.fold<int>(0, (sum, wallet) => sum + wallet.cents);
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Solde total',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        formatCents(total),
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 16),
                      StreamBuilder<MonthSummary>(
                        stream: database.watchMonthSummary(DateTime.now()),
                        builder: (context, summarySnapshot) {
                          final summary = summarySnapshot.data ??
                              const MonthSummary(incomeCents: 0, expenseCents: 0);
                          return Row(
                            children: [
                              _SummaryTile(
                                label: 'Revenus du mois',
                                value: formatCents(summary.incomeCents),
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(width: 16),
                              _SummaryTile(
                                label: 'Dépenses du mois',
                                value: formatCents(summary.expenseCents),
                                color: theme.colorScheme.error,
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Mes portefeuilles',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              if (balances.isEmpty)
                Text(
                  'Aucun portefeuille.',
                  style: theme.textTheme.bodyMedium,
                )
              else
                SizedBox(
                  height: 96,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: balances.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final wallet = balances[index];
                      return SizedBox(
                        width: 170,
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Labels.walletIcon(wallet.kind),
                                      size: 18,
                                      color: theme.colorScheme.primary,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        wallet.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.labelLarge,
                                      ),
                                    ),
                                  ],
                                ),
                                const Spacer(),
                                Text(
                                  formatCents(wallet.cents),
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              const SizedBox(height: 24),
              StreamBuilder<int>(
                stream: database.watchSavingsTotalCents(),
                builder: (context, savingsSnapshot) {
                  final total = savingsSnapshot.data ?? 0;
                  return Card(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: onOpenSavings,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: theme
                                  .colorScheme.secondaryContainer
                                  .withValues(alpha: 0.6),
                              child: const Icon(Icons.savings_outlined),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Épargne',
                                    style: theme.textTheme.titleSmall,
                                  ),
                                  Text(
                                    'Objectifs en cours',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color:
                                          theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              formatCents(total),
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(Icons.chevron_right, size: 20),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Dernières opérations',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: onOpenTransactions,
                    child: const Text('Voir tout'),
                  ),
                ],
              ),
              StreamBuilder<List<TxItem>>(
                stream: database.watchRecentTransactions(),
                builder: (context, snapshot) {
                  final items = snapshot.data ?? const <TxItem>[];
                  if (items.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Text(
                        'Aucune opération pour le moment. Ajoute ta première avec le bouton +.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    );
                  }
                  return Column(
                    children: [
                      for (final item in items)
                        TxTile(item: item, onTap: onOpenTransactions),
                    ],
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: theme.textTheme.titleSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
