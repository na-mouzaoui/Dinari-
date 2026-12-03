import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/format/dates.dart';
import '../../core/labels.dart';
import '../../core/widgets/animated_amount.dart';
import '../../core/widgets/reveal.dart';
import '../../data/database.dart';
import 'recurring_form_page.dart';

class RecurringPage extends StatelessWidget {
  const RecurringPage({super.key, required this.database});

  final AppDatabase database;

  Future<void> _add(BuildContext context) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => RecurringFormPage(database: database),
      ),
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Règle créée')),
      );
    }
  }

  Future<void> _edit(BuildContext context, RecurringRule rule) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            RecurringFormPage(database: database, existing: rule),
      ),
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Règle modifiée')),
      );
    }
  }

  Future<void> _delete(BuildContext context, RecurringRule rule) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer cette règle ?'),
        content: const Text(
          'Les opérations déjà générées sont conservées.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await database.deleteRecurringRule(rule.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Opérations récurrentes')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _add(context),
        child: const Icon(LucideIcons.plus),
      ),
      body: StreamBuilder<List<RecurringRule>>(
        stream: database.watchRecurringRules(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final rules = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              Text(
                'Les opérations dues sont générées automatiquement à l\'ouverture de l\'app.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              if (rules.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text(
                    'Aucune règle. Ajoute un salaire, un loyer ou un abonnement avec le bouton +.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                )
              else
                for (final (index, rule) in rules.indexed)
                  Reveal(
                    index: index,
                    child: _RuleCard(
                      rule: rule,
                      database: database,
                      onTap: () => _edit(context, rule),
                      onDelete: () => _delete(context, rule),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}

class _RuleCard extends StatelessWidget {
  const _RuleCard({
    required this.rule,
    required this.database,
    required this.onTap,
    required this.onDelete,
  });

  final RecurringRule rule;
  final AppDatabase database;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isIncome = rule.type == 'income';
    final isTransfer = rule.type == 'transfer';
    final amountColor = isIncome
        ? theme.colorScheme.primary
        : isTransfer
            ? theme.colorScheme.tertiary
            : theme.colorScheme.error;
    final iconColor = theme.colorScheme.onSurface;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        onLongPress: onDelete,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: iconColor.withValues(alpha: 0.08),
                child: Icon(
                  isTransfer ? LucideIcons.arrowLeftRight : LucideIcons.repeat,
                  color: iconColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      rule.name.isNotEmpty
                          ? rule.name
                          : (rule.note?.isNotEmpty == true
                              ? rule.note!
                              : Labels.txTypes[rule.type] ?? 'Opération'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                    Text(
                      '${Labels.frequencies[rule.frequency] ?? rule.frequency} · ${shortDate(rule.nextDate)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              AnimatedAmount(
                cents: isIncome || isTransfer
                    ? rule.amountCents
                    : -rule.amountCents,
                prefix: isIncome ? '+' : '',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: amountColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Switch(
                value: !rule.paused,
                onChanged: (active) =>
                    database.setRecurringPaused(rule.id, !active),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
