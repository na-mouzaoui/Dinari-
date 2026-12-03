import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/theme_controller.dart';
import '../../data/database.dart';
import '../budgets/budget_settings_page.dart';
import '../categories/categories_page.dart';
import '../recurring/recurring_page.dart';
import '../wallets/wallets_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({
    super.key,
    required this.themeController,
    required this.database,
  });

  final ThemeController themeController;
  final AppDatabase database;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Réglages')),
      body: ListView(
        children: [
          const _SectionHeader('Gestion'),
          ListTile(
            leading: const Icon(LucideIcons.wallet),
            title: const Text('Portefeuilles'),
            subtitle: const Text('Espèces, banque'),
            trailing: const Icon(LucideIcons.chevronRight),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => WalletsPage(database: database),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(LucideIcons.shapes),
            title: const Text('Catégories'),
            subtitle: const Text('Dépenses et revenus'),
            trailing: const Icon(LucideIcons.chevronRight),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => CategoriesPage(database: database),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(LucideIcons.pieChart),
            title: const Text('Méthode de budget'),
            subtitle: const Text('Règles et parts par catégorie'),
            trailing: const Icon(LucideIcons.chevronRight),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => BudgetSettingsPage(database: database),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(LucideIcons.repeat),
            title: const Text('Opérations récurrentes'),
            subtitle: const Text('Salaire, loyer, abonnements'),
            trailing: const Icon(LucideIcons.chevronRight),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => RecurringPage(database: database),
              ),
            ),
          ),
          const Divider(height: 32),
          const _SectionHeader('Apparence'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ListenableBuilder(
              listenable: themeController,
              builder: (context, _) {
                return SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment(
                      value: ThemeMode.light,
                      icon: Icon(LucideIcons.sun),
                      label: Text('Clair'),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      icon: Icon(LucideIcons.moon),
                      label: Text('Sombre'),
                    ),
                    ButtonSegment(
                      value: ThemeMode.system,
                      icon: Icon(LucideIcons.sunMoon),
                      label: Text('Auto'),
                    ),
                  ],
                  selected: {themeController.mode},
                  onSelectionChanged: (selection) =>
                      themeController.setMode(selection.first),
                );
              },
            ),
          ),
          const Divider(height: 32),
          const _SectionHeader('Données'),
          ListTile(
            leading: const Icon(LucideIcons.arrowLeftRight),
            title: const Text('Devise'),
            subtitle: const Text('Dinar algérien (DZD)'),
            trailing: Text('DA', style: theme.textTheme.labelLarge),
          ),
          ListTile(
            leading: const Icon(LucideIcons.hardDrive),
            title: const Text('Stockage'),
            subtitle: const Text('100 % local, aucun compte, aucune connexion'),
          ),
          const Divider(height: 32),
          const _SectionHeader('À propos'),
          ListTile(
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/branding/logo.png',
                width: 32,
                height: 32,
              ),
            ),
            title: const Text('Dinari'),
            subtitle: const Text('Version 0.1.0 — phase 4'),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        label,
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
