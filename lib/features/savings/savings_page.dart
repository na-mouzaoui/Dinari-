import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/format/dates.dart';
import '../../core/widgets/animated_amount.dart';
import '../../core/widgets/reveal.dart';
import '../../data/database.dart';
import 'goal_detail_page.dart';
import 'goal_dialog.dart';

class SavingsPage extends StatelessWidget {
  const SavingsPage({super.key, required this.database});

  final AppDatabase database;

  Future<void> _addGoal(BuildContext context) async {
    final result = await showDialog<GoalDraft>(
      context: context,
      builder: (_) => const GoalDialog(),
    );
    if (result == null) return;
    await database.addSavingsGoal(
      name: result.name,
      targetCents: result.targetCents,
      targetDate: result.targetDate,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Épargne')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addGoal(context),
        child: const Icon(LucideIcons.plus),
      ),
      body: StreamBuilder<List<SavingsGoalProgress>>(
        stream: database.watchSavingsGoals(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final goals = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
            children: [
              // Pas de carte ici : le total doit rester distinct de la
              // carte « Solde total » du tableau de bord.
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        LucideIcons.piggyBank,
                        size: 16,
                        color: theme.colorScheme.tertiary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Total épargné',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  StreamBuilder<int>(
                    stream: database.watchSavingsTotalCents(),
                    builder: (context, totalSnapshot) {
                      return AnimatedAmount(
                        cents: totalSnapshot.data ?? 0,
                        count: true,
                        style: TextStyle(
                          fontSize: 34,
                          height: 1.1,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.8,
                          color: theme.colorScheme.primary,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${goals.length} objectif${goals.length > 1 ? 's' : ''}',
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              if (goals.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text(
                    'Aucun objectif pour le moment. Crée ton premier avec le bouton +.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                )
              else
                for (final (index, progress) in goals.indexed) ...[
                  Reveal(
                    index: index,
                    child: _GoalCard(
                      progress: progress,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => GoalDetailPage(
                            database: database,
                            goalId: progress.goal.id,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
            ],
          );
        },
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({required this.progress, required this.onTap});

  final SavingsGoalProgress progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final goal = progress.goal;
    final ratio = progress.ratio.clamp(0.0, 1.0);
    final color = progress.isReached
        ? theme.colorScheme.tertiary
        : theme.colorScheme.primary;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(LucideIcons.piggyBank, color: color),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      goal.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  if (progress.isReached)
                    Icon(LucideIcons.circleCheck, color: color, size: 20),
                ],
              ),
              const SizedBox(height: 12),
              AnimatedProgress(
                value: ratio,
                color: color,
                height: 8,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedAmount(
                          cents: progress.savedCents,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          ' / ',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        AnimatedAmount(
                          cents: goal.targetCents,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${(progress.ratio * 100).round()} %',
                    style: theme.textTheme.labelLarge?.copyWith(color: color),
                  ),
                ],
              ),
              if (goal.targetDate != null) ...[
                const SizedBox(height: 4),
                Text(
                  'Objectif pour le ${shortDate(goal.targetDate!)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
