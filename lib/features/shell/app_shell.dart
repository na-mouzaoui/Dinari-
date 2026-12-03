import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/motion.dart';
import '../../core/theme/theme_controller.dart';
import '../../data/database.dart';
import '../budgets/budgets_page.dart';
import '../dashboard/dashboard_page.dart';
import '../savings/savings_page.dart';
import '../settings/settings_page.dart';
import '../transactions/transactions_page.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.database,
    required this.themeController,
  });

  final AppDatabase database;
  final ThemeController themeController;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> with SingleTickerProviderStateMixin {
  int _index = 0;

  /// Onglets déjà ouverts : les autres ne sont construits qu'à la première
  /// visite, pour que leurs animations d'apparition soient visibles.
  final Set<int> _opened = {0};

  late final AnimationController _pageEnter = AnimationController(
    vsync: this,
    duration: Motion.base,
    value: 1,
  );
  late final Animation<double> _pageFade = CurvedAnimation(
    parent: _pageEnter,
    curve: Motion.curve,
  );
  late final Animation<Offset> _pageSlide = Tween(
    begin: const Offset(0, 0.02),
    end: Offset.zero,
  ).animate(_pageFade);

  @override
  void dispose() {
    _pageEnter.dispose();
    super.dispose();
  }

  void _select(int value) {
    if (value == _index) return;
    setState(() {
      _index = value;
      _opened.add(value);
    });
    _pageEnter.forward(from: 0);
  }

  Widget _page(int index) {
    if (!_opened.contains(index)) return const SizedBox.shrink();
    return switch (index) {
      0 => DashboardPage(
          database: widget.database,
          onOpenTransactions: () => _select(1),
          onOpenSavings: () => _select(3),
        ),
      1 => TransactionsPage(database: widget.database),
      2 => BudgetsPage(database: widget.database),
      3 => SavingsPage(database: widget.database),
      _ => SettingsPage(
          database: widget.database,
          themeController: widget.themeController,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FadeTransition(
        opacity: _pageFade,
        child: SlideTransition(
          position: _pageSlide,
          child: IndexedStack(
            index: _index,
            children: [for (var i = 0; i < 5; i++) _page(i)],
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        animationDuration: Motion.base,
        onDestinationSelected: _select,
        destinations: [
          _destination(
            index: 0,
            label: 'Accueil',
            icon: LucideIcons.layoutDashboard,
          ),
          _destination(
            index: 1,
            label: 'Transactions',
            icon: LucideIcons.receiptText,
          ),
          _destination(
            index: 2,
            label: 'Budgets',
            icon: LucideIcons.pieChart,
          ),
          _destination(
            index: 3,
            label: 'Épargne',
            icon: LucideIcons.piggyBank,
          ),
          _destination(
            index: 4,
            label: 'Réglages',
            icon: LucideIcons.settings,
          ),
        ],
      ),
    );
  }

  NavigationDestination _destination({
    required int index,
    required String label,
    required IconData icon,
  }) {
    return NavigationDestination(
      icon: _AnimatedNavIcon(icon: icon, active: _index == index),
      selectedIcon: _AnimatedNavIcon(icon: icon, active: _index == index),
      label: label,
    );
  }
}

/// Icône de navigation : léger rebond à la sélection, la couleur et
/// l'indicateur étant animés par la [NavigationBar].
class _AnimatedNavIcon extends StatelessWidget {
  const _AnimatedNavIcon({required this.icon, required this.active});

  final IconData icon;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: active ? 1.18 : 1,
      duration: Motion.base,
      curve: Motion.emphasize,
      child: Icon(icon),
    );
  }
}
