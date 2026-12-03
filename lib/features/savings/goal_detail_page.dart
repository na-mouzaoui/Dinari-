import 'package:drift/drift.dart' show Value;
import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/format/amount_input_formatter.dart';
import '../../core/format/dates.dart';
import '../../core/format/money.dart';
import '../../core/widgets/animated_amount.dart';
import '../../core/widgets/reveal.dart';
import '../../data/database.dart';
import 'goal_dialog.dart';

class GoalDetailPage extends StatefulWidget {
  const GoalDetailPage({
    super.key,
    required this.database,
    required this.goalId,
  });

  final AppDatabase database;
  final int goalId;

  @override
  State<GoalDetailPage> createState() => _GoalDetailPageState();
}

class _GoalDetailPageState extends State<GoalDetailPage> {
  Stream<SavingsGoalProgress?> get _goalStream =>
      widget.database.watchSavingsGoals().map((goals) {
        for (final progress in goals) {
          if (progress.goal.id == widget.goalId) return progress;
        }
        return null;
      });

  Future<void> _edit(SavingsGoal goal) async {
    final draft = await showDialog<GoalDraft>(
      context: context,
      builder: (_) => GoalDialog(initial: goal),
    );
    if (draft == null) return;
    await widget.database.updateSavingsGoal(
      goal.copyWith(
        name: draft.name,
        targetCents: draft.targetCents,
        targetDate: Value(draft.targetDate),
      ),
    );
  }

  Future<void> _delete(SavingsGoal goal) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer cet objectif ?'),
        content: const Text(
          'Les versements associés seront supprimés et les montants ne seront pas remboursés aux portefeuilles.',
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
    if (ok != true) return;
    await widget.database.deleteSavingsGoal(goal.id);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _addEntry({
    required int goalId,
    required bool withdrawal,
  }) async {
    final wallets = await widget.database.watchWallets().first;
    if (!mounted) return;
    if (wallets.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Crée d\'abord un portefeuille.')),
      );
      return;
    }
    final draft = await showDialog<_EntryDraft>(
      context: context,
      builder: (_) => _EntryDialog(
        withdrawal: withdrawal,
        wallets: wallets,
      ),
    );
    if (draft == null) return;
    await widget.database.addSavingsEntry(
      goalId: goalId,
      amountCents: withdrawal ? -draft.amountCents : draft.amountCents,
      walletId: draft.walletId,
      note: draft.note,
      date: DateTime.now(),
    );
  }

  Future<void> _deleteEntry(SavingsEntryItem item) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer ce mouvement ?'),
        content: const Text('L\'opération sera retirée de l\'historique.'),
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
      await widget.database.deleteSavingsEntry(item.entry.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return StreamBuilder<SavingsGoalProgress?>(
      stream: _goalStream,
      builder: (context, snapshot) {
        final progress = snapshot.data;
        if (progress == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Objectif')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        final goal = progress.goal;
        final ratio = progress.ratio.clamp(0.0, 1.0);
        final color = progress.isReached
            ? theme.colorScheme.tertiary
            : theme.colorScheme.primary;
        return Scaffold(
          appBar: AppBar(
            title: Text(goal.name),
            actions: [
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') _edit(goal);
                  if (value == 'delete') _delete(goal);
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('Modifier')),
                  PopupMenuItem(value: 'delete', child: Text('Supprimer')),
                ],
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: AnimatedAmount(
                              cents: progress.savedCents,
                              count: true,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: color,
                              ),
                            ),
                          ),
                          Text(
                            '${(progress.ratio * 100).round()} %',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: color,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            'sur ',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          AnimatedAmount(
                            cents: goal.targetCents,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      AnimatedProgress(
                        value: ratio,
                        color: color,
                        height: 10,
                      ),
                      const SizedBox(height: 12),
                      if (progress.isReached)
                        Text(
                          'Objectif atteint !',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        )
                      else
                        Row(
                          children: [
                            Text(
                              'Reste ',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            AnimatedAmount(
                              cents: progress.remainingCents,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              ' à épargner',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      if (goal.targetDate != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Échéance : ${shortDate(goal.targetDate!)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () =>
                          _addEntry(goalId: goal.id, withdrawal: false),
                      icon: const Icon(LucideIcons.plus),
                      label: const Text('Verser'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () =>
                          _addEntry(goalId: goal.id, withdrawal: true),
                      icon: const Icon(LucideIcons.minus),
                      label: const Text('Retirer'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'Historique',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              StreamBuilder<List<SavingsEntryItem>>(
                stream: widget.database.watchSavingsEntries(goal.id),
                builder: (context, entriesSnapshot) {
                  final items = entriesSnapshot.data ?? const <SavingsEntryItem>[];
                  if (items.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Text(
                        'Aucun versement.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    );
                  }
                  return Column(
                    children: [
                      for (final (index, item) in items.indexed)
                        Reveal(
                          index: index,
                          child: ListTile(
                            onLongPress: () => _deleteEntry(item),
                            leading: CircleAvatar(
                              backgroundColor: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.08),
                              child: Icon(
                                item.entry.amountCents >= 0
                                    ? LucideIcons.arrowDown
                                    : LucideIcons.arrowUp,
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                            title: AnimatedAmount(
                              cents: item.entry.amountCents,
                              prefix: item.entry.amountCents >= 0 ? '+' : '',
                              style: theme.textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              [
                                shortDate(item.entry.date),
                                if (item.walletName != null)
                                  item.walletName!,
                                if (item.entry.note != null &&
                                    item.entry.note!.isNotEmpty)
                                  item.entry.note!,
                              ].join(' · '),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _EntryDraft {
  const _EntryDraft({
    required this.amountCents,
    required this.walletId,
    this.note,
  });

  final int amountCents;
  final int walletId;
  final String? note;
}

class _EntryDialog extends StatefulWidget {
  const _EntryDialog({required this.withdrawal, required this.wallets});

  final bool withdrawal;
  final List<Wallet> wallets;

  @override
  State<_EntryDialog> createState() => _EntryDialogState();
}

class _EntryDialogState extends State<_EntryDialog> {
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  late int _walletId;
  String? _error;

  @override
  void initState() {
    super.initState();
    _walletId = widget.wallets.first.id;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _submit() {
    final cents = parseAmountToCents(_amountController.text);
    if (cents == null || cents <= 0) {
      setState(() => _error = 'Montant invalide.');
      return;
    }
    final note = _noteController.text.trim();
    Navigator.of(context).pop(
      _EntryDraft(
        amountCents: cents,
        walletId: _walletId,
        note: note.isEmpty ? null : note,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.withdrawal ? 'Retirer' : 'Verser';
    return AlertDialog(
      title: Text(title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _amountController,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [ThousandsSeparatorInputFormatter()],
            decoration: const InputDecoration(
              labelText: 'Montant',
              suffixText: 'DA',
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            initialValue: _walletId,
            decoration: InputDecoration(
              labelText: widget.withdrawal ? 'Vers' : 'Depuis',
            ),
            items: widget.wallets
                .map(
                  (wallet) => DropdownMenuItem(
                    value: wallet.id,
                    child: Text(wallet.name),
                  ),
                )
                .toList(),
            onChanged: (value) => setState(() => _walletId = value ?? _walletId),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _noteController,
            decoration: const InputDecoration(labelText: 'Note (facultatif)'),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        FilledButton(onPressed: _submit, child: Text(title)),
      ],
    );
  }
}
