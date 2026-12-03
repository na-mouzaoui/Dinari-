import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/labels.dart';
import '../../core/widgets/animated_amount.dart';
import '../../core/widgets/gradient_card.dart';
import '../../core/widgets/reveal.dart';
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
    final scheme = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: Image.asset(
                'assets/branding/logo.png',
                width: 30,
                height: 30,
              ),
            ),
            const SizedBox(width: 10),
            const Text('Dinari'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _add(context),
        child: const Icon(LucideIcons.plus, size: 28),
      ),
      body: StreamBuilder<List<WalletBalance>>(
        stream: database.watchWalletBalances(),
        builder: (context, balancesSnapshot) {
          final balances = balancesSnapshot.data ?? const <WalletBalance>[];
          final total =
              balances.fold<int>(0, (sum, wallet) => sum + wallet.cents);
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
            children: [
              GradientCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Solde total',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Color(0xCCFFFFFF),
                      ),
                    ),
                    const SizedBox(height: 6),
                    AnimatedAmount(
                      cents: total,
                      count: true,
                      style: const TextStyle(
                        fontSize: 36,
                        height: 1.1,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.8,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              // Seul le solde a une carte : revenus, dépenses et épargne
              // restent des chiffres nus, différenciés par la couleur.
              StreamBuilder<MonthSummary>(
                stream: database.watchMonthSummary(DateTime.now()),
                builder: (context, summarySnapshot) {
                  final summary = summarySnapshot.data ??
                      const MonthSummary(incomeCents: 0, expenseCents: 0);
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _MonthFigure(
                        label: 'Revenus du mois',
                        cents: summary.incomeCents,
                        icon: LucideIcons.arrowDownLeft,
                        color: scheme.tertiary,
                      ),
                      const SizedBox(width: 24),
                      _MonthFigure(
                        label: 'Dépenses du mois',
                        cents: summary.expenseCents,
                        icon: LucideIcons.arrowUpRight,
                        color: scheme.error,
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 26),
              StreamBuilder<int>(
                stream: database.watchSavingsTotalCents(),
                builder: (context, savingsSnapshot) {
                  return InkWell(
                    onTap: onOpenSavings,
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 6,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      LucideIcons.piggyBank,
                                      size: 15,
                                      color: scheme.tertiary,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Épargne totale',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w500,
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                AnimatedAmount(
                                  cents: savingsSnapshot.data ?? 0,
                                  count: true,
                                  style: TextStyle(
                                    fontSize: 30,
                                    height: 1.1,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.8,
                                    color: scheme.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            LucideIcons.chevronRight,
                            size: 22,
                            color: scheme.onSurfaceVariant,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 26),
              Text(
                'Mes portefeuilles',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              if (balances.isEmpty)
                Text('Aucun portefeuille.', style: theme.textTheme.bodyMedium)
              else
                SizedBox(
                  height: 108,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    clipBehavior: Clip.none,
                    itemCount: balances.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (context, index) => Reveal(
                      index: index,
                      child: _WalletCard(wallet: balances[index]),
                    ),
                  ),
                ),
              const SizedBox(height: 24),
              const Divider(height: 1),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Dernières opérations',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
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
                      padding: const EdgeInsets.symmetric(vertical: 28),
                      child: Column(
                        children: [
                          Icon(
                            LucideIcons.receiptText,
                            size: 44,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Aucune opération pour le moment.\nAjoute ta première avec le bouton +.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  return Column(
                    children: [
                      for (final (index, item) in items.indexed)
                        Reveal(
                          index: index,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: TxTile(
                              item: item,
                              onTap: onOpenTransactions,
                            ),
                          ),
                        ),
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

class _MonthFigure extends StatelessWidget {
  const _MonthFigure({
    required this.label,
    required this.cents,
    required this.icon,
    required this.color,
  });

  final String label;
  final int cents;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          AnimatedAmount(
            cents: cents,
            count: true,
            style: TextStyle(
              fontSize: 21,
              height: 1.1,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _WalletCard extends StatelessWidget {
  const _WalletCard({required this.wallet});

  final WalletBalance wallet;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      width: 172,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.8),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Labels.walletIcon(wallet.kind),
                  size: 17,
                  color: scheme.primary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  wallet.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const Spacer(),
          AnimatedAmount(
            cents: wallet.cents,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
