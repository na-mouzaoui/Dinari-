import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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
        return LucideIcons.landmark;
      default:
        return LucideIcons.banknote;
    }
  }

  static IconData categoryIcon(String? key) {
    switch (key) {
      case 'food':
        return LucideIcons.utensils;
      case 'transport':
        return LucideIcons.bus;
      case 'home':
        return LucideIcons.house;
      case 'receipt':
        return LucideIcons.receipt;
      case 'health':
        return LucideIcons.hospital;
      case 'school':
        return LucideIcons.graduationCap;
      case 'leisure':
        return LucideIcons.gamepad2;
      case 'shopping':
        return LucideIcons.shirt;
      case 'family':
        return LucideIcons.users;
      case 'salary':
        return LucideIcons.briefcase;
      case 'bonus':
        return LucideIcons.star;
      case 'sale':
        return LucideIcons.tag;
      case 'aid':
        return LucideIcons.heartHandshake;
      default:
        return LucideIcons.shapes;
    }
  }
}
