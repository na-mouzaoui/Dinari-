import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/format/amount_input_formatter.dart';
import '../../core/format/money.dart';
import '../../core/labels.dart';
import '../../core/widgets/animated_amount.dart';
import '../../core/widgets/reveal.dart';
import '../../data/database.dart';

class WalletsPage extends StatelessWidget {
  const WalletsPage({super.key, required this.database});

  final AppDatabase database;

  Future<void> _showDialog(
    BuildContext context, {
    WalletBalance? wallet,
  }) async {
    final nameController = TextEditingController(text: wallet?.name ?? '');
    final balanceController = TextEditingController(text: '0');
    var kind = wallet?.kind ?? 'cash';
    final isNew = wallet == null;

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(isNew ? 'Nouveau portefeuille' : 'Modifier'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    autofocus: true,
                    decoration: const InputDecoration(labelText: 'Nom'),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: kind,
                    decoration: const InputDecoration(labelText: 'Type'),
                    items: Labels.walletKinds.entries
                        .map(
                          (e) => DropdownMenuItem(
                            value: e.key,
                            child: Text(e.value),
                          ),
                        )
                        .toList(),
                    onChanged: (value) =>
                        setDialogState(() => kind = value ?? 'cash'),
                  ),
                  if (isNew) ...[
                    const SizedBox(height: 12),
                    TextField(
                      controller: balanceController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [ThousandsSeparatorInputFormatter()],
                      decoration: const InputDecoration(
                        labelText: 'Solde initial',
                        suffixText: 'DA',
                      ),
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Annuler'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: const Text('Enregistrer'),
                ),
              ],
            );
          },
        );
      },
    );

    if (saved != true) return;
    final name = nameController.text.trim();
    if (name.isEmpty) return;
    if (isNew) {
      final cents = parseAmountToCents(balanceController.text) ?? 0;
      await database.addWallet(
        name: name,
        kind: kind,
        initialBalanceCents: cents,
      );
    } else {
      await database.updateWalletInfo(id: wallet.id, name: name, kind: kind);
    }
  }

  Future<void> _delete(BuildContext context, WalletBalance wallet) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer ce portefeuille ?'),
        content: Text('« ${wallet.name} » sera définitivement supprimé.'),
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
    try {
      await database.deleteWallet(wallet.id);
    } on StateError catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Portefeuilles')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showDialog(context),
        child: const Icon(LucideIcons.plus),
      ),
      body: StreamBuilder<List<WalletBalance>>(
        stream: database.watchWalletBalances(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final wallets = snapshot.data!;
          if (wallets.isEmpty) {
            return const Center(child: Text('Aucun portefeuille.'));
          }
          return ListView.separated(
            itemCount: wallets.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final wallet = wallets[index];
              return Reveal(
                index: index,
                child: ListTile(
                  leading: CircleAvatar(
                    child: Icon(Labels.walletIcon(wallet.kind)),
                  ),
                  title: Text(wallet.name),
                  subtitle: Text(
                    Labels.walletKinds[wallet.kind] ?? wallet.kind,
                  ),
                  trailing: AnimatedAmount(
                    cents: wallet.cents,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  onTap: () => _showDialog(context, wallet: wallet),
                  onLongPress: () => _delete(context, wallet),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
