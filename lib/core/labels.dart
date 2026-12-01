import 'package:material_ui/material_ui.dart';

/// Libellés et icônes partagés pour les types de données.
class Labels {
  const Labels._();

  static const walletKinds = <String, String>{
    'cash': 'Espèces',
    'bank': 'Banque',
  };

  static const txTypes = <String, String>{
    'expense': 'Dépense',
    'income': 'Revenu',
    'transfer': 'Virement',
  };

  static const categoryKinds = <String, String>{
    'expense': 'Dépenses',
    'income': 'Revenus',
  };

  static const frequencies = <String, String>{
    'daily': 'Quotidien',
    'weekly': 'Hebdomadaire',
    'monthly': 'Mensuel',
    'yearly': 'Annuel',
  };

  static const budgetGroups = <String, String>{
    'needs': 'Besoins',
    'wants': 'Envies',
  };

  static IconData walletIcon(String kind) {
    switch (kind) {
      case 'bank':
        return Icons.account_balance_outlined;
      default:
        return Icons.payments_outlined;
    }
  }

  static IconData categoryIcon(String? key) {
    switch (key) {
      case 'food':
        return Icons.restaurant_outlined;
      case 'transport':
        return Icons.directions_bus_outlined;
      case 'home':
        return Icons.home_outlined;
      case 'receipt':
        return Icons.receipt_outlined;
      case 'health':
        return Icons.local_hospital_outlined;
      case 'school':
        return Icons.school_outlined;
      case 'leisure':
        return Icons.sports_esports_outlined;
      case 'shopping':
        return Icons.checkroom_outlined;
      case 'family':
        return Icons.family_restroom_outlined;
      case 'salary':
        return Icons.work_outline;
      case 'bonus':
        return Icons.star_outline;
      case 'sale':
        return Icons.sell_outlined;
      case 'aid':
        return Icons.volunteer_activism_outlined;
      default:
        return Icons.category_outlined;
    }
  }
}
