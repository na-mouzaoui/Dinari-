import 'package:material_ui/material_ui.dart';

/// Durées, courbes et décalages partagés par les animations de l'app.
///
/// Les animations sont volontairement toujours actives : elles font partie de
/// l'identité de l'app et ne dépendent pas du réglage système
/// « supprimer les animations », qui les rendait invisibles sur certains
/// téléphones (mode économie d'énergie, options de développement).
class Motion {
  const Motion._();

  /// Micro-interactions (icônes, changements d'état).
  static const Duration fast = Duration(milliseconds: 200);

  /// Transition standard (pages, listes).
  static const Duration base = Duration(milliseconds: 320);

  /// Animations longues (montants, barres de progression).
  static const Duration slow = Duration(milliseconds: 520);

  /// Décalage entre deux éléments d'une liste.
  static const Duration stagger = Duration(milliseconds: 55);

  static const Curve curve = Curves.easeOutCubic;
  static const Curve emphasize = Curves.easeOutBack;
}
