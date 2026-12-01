import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../format/money.dart';
import '../labels.dart';

class TxTile extends StatelessWidget {
  const TxTile({super.key, required this.item, this.onTap, this.onDelete});

  final TxItem item;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tx = item.tx;
    final isIncome = tx.type == 'income';
    final isTransfer = tx.type == 'transfer';
    final color = isIncome
        ? theme.colorScheme.primary
        : isTransfer
            ? theme.colorScheme.tertiary
            : theme.colorScheme.error;
    final sign = isIncome ? '+' : (isTransfer ? '' : '-');
    final title = tx.type == 'transfer'
        ? '${item.walletName} → ${item.toWalletName ?? '?'}'
        : (tx.name?.isNotEmpty == true
            ? tx.name!
            : (item.category?.name ?? Labels.txTypes[tx.type] ?? 'Opération'));
    final subtitle = isTransfer
        ? 'Virement'
        : '${item.walletName}${tx.note != null && tx.note!.isNotEmpty ? ' · ${tx.note}' : ''}';

    return ListTile(
      onTap: onTap,
      onLongPress: onDelete,
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.12),
        child: Icon(
          isTransfer
              ? Icons.swap_horiz
              : Labels.categoryIcon(item.category?.icon),
          color: color,
        ),
      ),
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Text(
        '$sign${formatCents(tx.amountCents)}',
        style: theme.textTheme.titleSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
