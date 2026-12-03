import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/format/amount_input_formatter.dart';
import '../../core/format/dates.dart';
import '../../core/format/money.dart';
import '../../data/database.dart';

class GoalDraft {
  const GoalDraft({
    required this.name,
    required this.targetCents,
    this.targetDate,
  });

  final String name;
  final int targetCents;
  final DateTime? targetDate;
}

/// Dialogue de création ou de modification d'un objectif d'épargne.
class GoalDialog extends StatefulWidget {
  const GoalDialog({super.key, this.initial});

  final SavingsGoal? initial;

  @override
  State<GoalDialog> createState() => _GoalDialogState();
}

class _GoalDialogState extends State<GoalDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _targetController;
  DateTime? _date;
  String? _error;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _nameController = TextEditingController(text: initial?.name ?? '');
    _targetController = TextEditingController(
      text: initial == null ? '' : formatCentsPlain(initial.targetCents),
    );
    _date = initial?.targetDate;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now.add(const Duration(days: 30)),
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _date = DateTime(picked.year, picked.month, picked.day));
    }
  }

  void _submit() {
    final name = _nameController.text.trim();
    final target = parseAmountToCents(_targetController.text);
    if (name.isEmpty) {
      setState(() => _error = 'Donne un nom à l\'objectif.');
      return;
    }
    if (target == null || target <= 0) {
      setState(() => _error = 'Montant cible invalide.');
      return;
    }
    Navigator.of(context).pop(
      GoalDraft(name: name, targetCents: target, targetDate: _date),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.initial == null ? 'Nouvel objectif' : 'Modifier l\'objectif',
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameController,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Nom'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _targetController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [ThousandsSeparatorInputFormatter()],
            decoration: const InputDecoration(
              labelText: 'Montant cible',
              suffixText: 'DA',
            ),
          ),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(LucideIcons.calendarDays),
            title: Text(_date == null ? 'Aucune échéance' : shortDate(_date!)),
            trailing: _date == null
                ? TextButton(onPressed: _pickDate, child: const Text('Ajouter'))
                : IconButton(
                    onPressed: () => setState(() => _date = null),
                    icon: const Icon(LucideIcons.x),
                  ),
          ),
          if (_error != null)
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(widget.initial == null ? 'Créer' : 'Enregistrer'),
        ),
      ],
    );
  }
}
