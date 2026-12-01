/// Calcule un pourcentage d'un montant en centimes, arrondi.
int percentOfCents(int amountCents, int percent) {
  return (amountCents * percent / 100).round();
}

/// Vérifie qu'une répartition de pourcentages fait bien 100.
bool percentagesValid(int needs, int wants, int savings) {
  return needs >= 0 &&
      wants >= 0 &&
      savings >= 0 &&
      needs + wants + savings == 100;
}
