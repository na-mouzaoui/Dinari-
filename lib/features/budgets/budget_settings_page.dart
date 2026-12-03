import 'package:flutter/services.dart' show FilteringTextInputFormatter;
import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/budget_math.dart';
import '../../core/labels.dart';
import '../../data/database.dart';

class BudgetSettingsPage extends StatefulWidget {
  const BudgetSettingsPage({super.key, required this.database});

  final AppDatabase database;

  @override
  State<BudgetSettingsPage> createState() => _BudgetSettingsPageState();
}

class _BudgetSettingsPageState extends State<BudgetSettingsPage> {
  bool _loading = true;
  String _method = 'none';
  final _needsController = TextEditingController(text: '50');
  final _wantsController = TextEditingController(text: '30');
  final _savingsController = TextEditingController(text: '20');
  final Map<int, String> _groups = {};
  final Map<int, TextEditingController> _weights = {};
  List<Category> _categories = const [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final config = await widget.database.loadBudgetConfig();
    final categories =
        await widget.database.watchCategories(kind: 'expense').first;
    if (!mounted) return;
    setState(() {
      _method = config.method;
      _needsController.text = '${config.needsPercent}';
      _wantsController.text = '${config.wantsPercent}';
      _savingsController.text = '${config.savingsPercent}';
      _categories = categories;
      _groups
        ..clear()
        ..addAll({for (final c in categories) c.id: c.budgetGroup});
      _weights
        ..clear()
        ..addAll({
          for (final c in categories)
            c.id: TextEditingController(text: '${c.weightPercent}'),
        });
      _loading = false;
    });
  }

  @override
  void dispose() {
    _needsController.dispose();
    _wantsController.dispose();
    _savingsController.dispose();
    for (final controller in _weights.values) {
      controller.dispose();
    }
    super.dispose();
  }

  int _weightOf(int categoryId) =>
      int.tryParse(_weights[categoryId]?.text ?? '') ?? 0;

  (int, int, int) _percentagesFor(String method) {
    switch (method) {
      case '50_30_20':
        return (50, 30, 20);
      case '70_20_10':
        return (70, 20, 10);
      case '80_20':
        return (80, 20, 0);
      case 'custom':
        return (
          int.tryParse(_needsController.text) ?? 50,
          int.tryParse(_wantsController.text) ?? 30,
          int.tryParse(_savingsController.text) ?? 20,
        );
      default:
        return (0, 0, 0);
    }
  }

  int _sumForGroup(String group) {
    var sum = 0;
    for (final category in _categories) {
      if (_groups[category.id] == group) {
        sum += _weightOf(category.id);
      }
    }
    return sum;
  }

  Future<void> _save() async {
    final usesPercentages = _method != 'none';
    if (_method == 'custom') {
      final needs = int.tryParse(_needsController.text) ?? -1;
      final wants = int.tryParse(_wantsController.text) ?? -1;
      final savings = int.tryParse(_savingsController.text) ?? -1;
      if (!percentagesValid(needs, wants, savings)) {
        setState(() => _error =
            'La somme des pourcentages doit être égale à 100 %.');
        return;
      }
    }
    if (usesPercentages) {
      final needs = _sumForGroup('needs');
      final wants = _sumForGroup('wants');
      if (needs != 100) {
        setState(() =>
            _error = 'La somme des parts Besoins doit faire 100 % (actuel : $needs %).');
        return;
      }
      if (wants != 100) {
        setState(() =>
            _error = 'La somme des parts Envies doit faire 100 % (actuel : $wants %).');
        return;
      }
    }
    final updated = _categories
        .map(
          (category) => category.copyWith(
            budgetGroup: _groups[category.id] ?? 'needs',
            weightPercent: _weightOf(category.id),
          ),
        )
        .toList();
    await widget.database.saveCategoryBudgetConfig(updated);
    await widget.database.saveBudgetMethod(
      method: _method,
      needs: int.tryParse(_needsController.text) ?? 50,
      wants: int.tryParse(_wantsController.text) ?? 30,
      savings: int.tryParse(_savingsController.text) ?? 20,
    );
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final usesPercentages = _method != 'none';
    return Scaffold(
      appBar: AppBar(
        title: const Text('Méthode de budget'),
        actions: [
          TextButton(
            onPressed: _loading ? null : _save,
            child: const Text('Enregistrer'),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Choisis une méthode. Les montants sont calculés à partir des revenus enregistrés du mois.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                RadioGroup<String>(
                  groupValue: _method,
                  onChanged: (value) =>
                      setState(() => _method = value ?? 'none'),
                  child: Column(
                    children: [
                      for (final entry in BudgetConfig.methods.entries)
                        RadioListTile<String>(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          value: entry.key,
                          title: Text(entry.value),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _method == 'custom'
                          ? _PercentField(
                              label: 'Besoins',
                              controller: _needsController,
                            )
                          : _LockedPercentTile(
                              label: 'Besoins',
                              value: _percentagesFor(_method).$1,
                            ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _method == 'custom'
                          ? _PercentField(
                              label: 'Envies',
                              controller: _wantsController,
                            )
                          : _LockedPercentTile(
                              label: 'Envies',
                              value: _percentagesFor(_method).$2,
                            ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _method == 'custom'
                          ? _PercentField(
                              label: 'Épargne',
                              controller: _savingsController,
                            )
                          : _LockedPercentTile(
                              label: 'Épargne',
                              value: _percentagesFor(_method).$3,
                            ),
                    ),
                  ],
                ),
                if (usesPercentages) ...[
                  const Divider(height: 32),
                  Text(
                    'Parts par catégorie',
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Pour chaque groupe, la somme des parts doit faire exactement 100 %.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final category in _categories)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 5,
                            child: Text(
                              category.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Expanded(
                            flex: 4,
                            child: DropdownButtonFormField<String>(
                              initialValue:
                                  _groups[category.id] ?? 'needs',
                              decoration: const InputDecoration(
                                isDense: true,
                                border: InputBorder.none,
                              ),
                              items: Labels.budgetGroups.entries
                                  .map(
                                    (e) => DropdownMenuItem(
                                      value: e.key,
                                      child: Text(e.value),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) => setState(
                                () => _groups[category.id] = value ?? 'needs',
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            width: 78,
                            child: TextField(
                              controller: _weights[category.id],
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              decoration: const InputDecoration(
                                isDense: true,
                                suffixText: '%',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ],
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _save,
                  child: const Text('Enregistrer la méthode'),
                ),
              ],
            ),
    );
  }
}

class _LockedPercentTile extends StatelessWidget {
  const _LockedPercentTile({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        enabled: false,
        helperText: 'Verrouillé',
        helperStyle: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '$value %',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Icon(
            LucideIcons.lock,
            size: 16,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}

class _PercentField extends StatelessWidget {
  const _PercentField({required this.label, required this.controller});

  final String label;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: InputDecoration(labelText: label, suffixText: '%'),
    );
  }
}
