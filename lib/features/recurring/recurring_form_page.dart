import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart' show FilteringTextInputFormatter;
import 'package:material_ui/material_ui.dart';

import '../../core/format/dates.dart';
import '../../core/format/money.dart';
import '../../core/labels.dart';
import '../../data/database.dart';

class RecurringFormPage extends StatefulWidget {
  const RecurringFormPage({super.key, required this.database, this.existing});

  final AppDatabase database;
  final RecurringRule? existing;

  @override
  State<RecurringFormPage> createState() => _RecurringFormPageState();
}

class _RecurringFormPageState extends State<RecurringFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _nameController = TextEditingController();
  final _noteController = TextEditingController();

  late String _type;
  late String _frequency;
  DateTime _nextDate = DateTime.now();
  int? _walletId;
  int? _toWalletId;
  int? _categoryId;
  bool _loading = true;
  bool _saving = false;
  List<Wallet> _wallets = const [];
  List<Category> _categories = const [];
  String? _error;

  bool get _isEditing => widget.existing != null;
  bool get _isTransfer => _type == 'transfer';

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _type = existing?.type ?? 'expense';
    _frequency = existing?.frequency ?? 'monthly';
    if (existing != null) {
      _amountController.text = _plainAmount(existing.amountCents);
      _nameController.text = existing.name;
      _noteController.text = existing.note ?? '';
      _nextDate = existing.nextDate;
      _walletId = existing.walletId;
      _toWalletId = existing.toWalletId;
      _categoryId = existing.categoryId;
    }
    _load();
  }

  Future<void> _load() async {
    final wallets = await widget.database.watchWallets().first;
    final categories = await widget.database.watchCategories().first;
    if (!mounted) return;
    setState(() {
      _wallets = wallets;
      _categories = categories;
      _walletId ??= wallets.isNotEmpty ? wallets.first.id : null;
      _loading = false;
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    _nameController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  String _plainAmount(int cents) {
    final whole = cents ~/ 100;
    final frac = (cents % 100).toString().padLeft(2, '0');
    return '$whole,$frac';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _nextDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(
        () => _nextDate = DateTime(picked.year, picked.month, picked.day),
      );
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final cents = parseAmountToCents(_amountController.text);
    if (cents == null || cents <= 0) {
      setState(() => _error = 'Montant invalide.');
      return;
    }
    if (_walletId == null) {
      setState(() => _error = 'Choisis un portefeuille.');
      return;
    }
    if (_isTransfer && (_toWalletId == null || _toWalletId == _walletId)) {
      setState(() => _error = 'Choisis deux portefeuilles différents.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final note = _noteController.text.trim();
    final name = _nameController.text.trim();
    final date =
        DateTime(_nextDate.year, _nextDate.month, _nextDate.day, 12);
    try {
      if (_isEditing) {
        await widget.database.updateRecurringRule(
          widget.existing!.copyWith(
            name: name,
            type: _type,
            amountCents: cents,
            walletId: _walletId,
            toWalletId: Value(_isTransfer ? _toWalletId : null),
            categoryId: Value(_isTransfer ? null : _categoryId),
            note: Value(note.isEmpty ? null : note),
            frequency: _frequency,
            nextDate: date,
          ),
        );
      } else {
        await widget.database.addRecurringRule(
          name: name,
          type: _type,
          amountCents: cents,
          walletId: _walletId!,
          toWalletId: _isTransfer ? _toWalletId : null,
          categoryId: _isTransfer ? null : _categoryId,
          note: note.isEmpty ? null : note,
          frequency: _frequency,
          nextDate: date,
        );
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (_) {
      setState(() {
        _saving = false;
        _error = 'Enregistrement impossible.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Modifier la règle' : 'Nouvelle règle',
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'expense', label: Text('Dépense')),
                      ButtonSegment(value: 'income', label: Text('Revenu')),
                      ButtonSegment(value: 'transfer', label: Text('Virement')),
                    ],
                    selected: {_type},
                    onSelectionChanged: (selection) => setState(() {
                      _type = selection.first;
                      _categoryId = null;
                      _toWalletId = null;
                    }),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _nameController,
                    autofocus: true,
                    decoration: const InputDecoration(
                      labelText: 'Nom',
                      hintText: 'Ex. Netflix',
                    ),
                    validator: (value) =>
                        (value == null || value.trim().isEmpty)
                            ? 'Nom obligatoire'
                            : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _amountController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,\s]')),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Montant',
                      suffixText: 'DA',
                    ),
                    validator: (value) {
                      final cents = parseAmountToCents(value ?? '');
                      if (cents == null || cents <= 0) return 'Montant invalide';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<int>(
                    initialValue: _walletId,
                    decoration: InputDecoration(
                      labelText: _isTransfer ? 'Depuis' : 'Portefeuille',
                    ),
                    items: _wallets
                        .map(
                          (w) => DropdownMenuItem(
                            value: w.id,
                            child: Text(w.name),
                          ),
                        )
                        .toList(),
                    onChanged: (value) => setState(() => _walletId = value),
                  ),
                  if (_isTransfer) ...[
                    const SizedBox(height: 16),
                    DropdownButtonFormField<int>(
                      initialValue: _toWalletId,
                      decoration: const InputDecoration(labelText: 'Vers'),
                      items: _wallets
                          .where((w) => w.id != _walletId)
                          .map(
                            (w) => DropdownMenuItem(
                              value: w.id,
                              child: Text(w.name),
                            ),
                          )
                          .toList(),
                      onChanged: (value) => setState(() => _toWalletId = value),
                    ),
                  ] else ...[
                    const SizedBox(height: 16),
                    DropdownButtonFormField<int>(
                      initialValue: _categoryId,
                      decoration: const InputDecoration(labelText: 'Catégorie'),
                      items: _categories
                          .where((c) => c.kind == _type)
                          .map(
                            (c) => DropdownMenuItem(
                              value: c.id,
                              child: Text(c.name),
                            ),
                          )
                          .toList(),
                      onChanged: (value) => setState(() => _categoryId = value),
                    ),
                  ],
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: _frequency,
                    decoration: const InputDecoration(labelText: 'Fréquence'),
                    items: Labels.frequencies.entries
                        .map(
                          (e) => DropdownMenuItem(
                            value: e.key,
                            child: Text(e.value),
                          ),
                        )
                        .toList(),
                    onChanged: (value) =>
                        setState(() => _frequency = value ?? 'monthly'),
                  ),
                  const SizedBox(height: 8),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.event_outlined),
                    title: const Text('Prochaine échéance'),
                    subtitle: Text(shortDate(_nextDate)),
                    trailing: TextButton(
                      onPressed: _pickDate,
                      child: const Text('Changer'),
                    ),
                  ),
                  TextFormField(
                    controller: _noteController,
                    decoration: const InputDecoration(
                      labelText: 'Note (facultatif)',
                    ),
                    maxLength: 120,
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _error!,
                      style:
                          TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                  ],
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    child: Text(_saving ? 'Enregistrement…' : 'Enregistrer'),
                  ),
                ],
              ),
            ),
    );
  }
}
