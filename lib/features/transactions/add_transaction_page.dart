import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart' show FilteringTextInputFormatter;
import 'package:material_ui/material_ui.dart';

import '../../core/format/dates.dart';
import '../../core/format/money.dart';
import '../../data/database.dart';

class AddTransactionPage extends StatefulWidget {
  const AddTransactionPage({super.key, required this.database, this.existing});

  final AppDatabase database;
  final MoneyTransaction? existing;

  @override
  State<AddTransactionPage> createState() => _AddTransactionPageState();
}

class _AddTransactionPageState extends State<AddTransactionPage> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _nameController = TextEditingController();
  final _noteController = TextEditingController();

  late String _type;
  DateTime _date = DateTime.now();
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
    if (existing != null) {
      _amountController.text = _plainAmount(existing.amountCents);
      _nameController.text = existing.name ?? '';
      _noteController.text = existing.note ?? '';
      _date = existing.date;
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
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _date = DateTime(picked.year, picked.month, picked.day, 12));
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
    try {
      if (_isEditing) {
        await widget.database.updateTransaction(
          widget.existing!.copyWith(
            amountCents: cents,
            walletId: _walletId,
            toWalletId: Value(_toWalletId),
            categoryId: Value(_categoryId),
            name: Value(name.isEmpty ? null : name),
            note: Value(note.isEmpty ? null : note),
            date: DateTime(_date.year, _date.month, _date.day, 12),
          ),
        );
      } else {
        await widget.database.addTransaction(
          type: _type,
          amountCents: cents,
          walletId: _walletId!,
          toWalletId: _isTransfer ? _toWalletId : null,
          categoryId: _isTransfer ? null : _categoryId,
          name: name.isEmpty || _isTransfer ? null : name,
          note: note.isEmpty ? null : note,
          date: DateTime(_date.year, _date.month, _date.day, 12),
        );
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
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
        title: Text(_isEditing ? 'Modifier l\'opération' : 'Nouvelle opération'),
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
                    onSelectionChanged: _isEditing
                        ? null
                        : (selection) => setState(() {
                              _type = selection.first;
                              _categoryId = null;
                              _toWalletId = null;
                            }),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _amountController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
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
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nom (facultatif)',
                      hintText: 'Ex. Courses',
                    ),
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
                  const SizedBox(height: 8),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.calendar_today_outlined),
                    title: const Text('Date'),
                    subtitle: Text(shortDate(_date)),
                    trailing: TextButton(
                      onPressed: _pickDate,
                      child: const Text('Changer'),
                    ),
                  ),
                  const SizedBox(height: 8),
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
                      style: TextStyle(color: Theme.of(context).colorScheme.error),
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
