import 'package:material_ui/material_ui.dart';

import '../../core/widgets/placeholder_page.dart';

class SavingsPage extends StatelessWidget {
  const SavingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderPage(
      title: 'Épargne',
      icon: Icons.savings_outlined,
      message: 'Objectifs d\'épargne avec montant cible et versements.',
      phase: 'phase 2',
    );
  }
}
