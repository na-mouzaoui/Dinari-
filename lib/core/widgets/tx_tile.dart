import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../data/database.dart';
import '../labels.dart';
import 'animated_amount.dart';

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
    final amountColor = isIncome
        ? theme.colorScheme.primary
        : isTransfer
            ? theme.colorScheme.tertiary
            : theme.colorScheme.error;
    final iconColor = theme.colorScheme.onSurface;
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
        backgroundColor: iconColor.withValues(alpha: 0.08),
        child: Icon(
          isTransfer
              ? LucideIcons.arrowLeftRight
              : Labels.categoryIcon(item.category?.icon),
          color: iconColor,
        ),
      ),
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: AnimatedAmount(
        cents: isIncome ? tx.amountCents : -tx.amountCents,
        prefix: isIncome ? '+' : '',
        style: theme.textTheme.titleSmall?.copyWith(
          color: amountColor,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
