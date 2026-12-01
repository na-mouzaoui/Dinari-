# Dinari

Application mobile de gestion de portefeuille personnel : suivre épargne, dépenses et revenus, **100 % hors ligne**.

## État

**Phase 4 — Budgets** terminée (en attente de validation).

## Stack

| Élément | Choix |
|---|---|
| Framework | Flutter 3.50.1 (stable) |
| Base de données | Drift (SQLite) |
| Mode | Hors ligne, local, sans compte |
| Cibles | Android + iOS |
| Package | `com.dinari.app` |
| Devise | DZD (`1 234,56 DA`) |

## Fonctionnalités

- Portefeuilles multiples (espèces, banque) + virements internes
- Revenus et dépenses avec catégories par défaut ou personnalisées, nom facultatif
- Soldes par portefeuille et solde total, résumé du mois
- Objectifs d'épargne avec versements et progression, retraits vers un portefeuille
- Transactions récurrentes : règles dépense/revenu/virement, générées à l'ouverture (phase 3)
- Budgets mensuels par catégorie avec méthodes (50/30/20, 70/20/10, 80/20, personnalisée)
- Graphiques et rapports (phase 5)
- Export / import (après V1, à rappeler)

## Démarrage

Prérequis : Flutter SDK, Android SDK + JDK (Android Studio).

```bash
flutter pub get
dart run build_runner build
flutter run
```

Tests (à cause du `$` dans le chemin) :

```bash
cd E:\Projet0\dinari_test_link   # jonction vers le projet
flutter test
```

Build Android :

```bash
flutter build apk --debug
```

## Structure

```
lib/
  app.dart            # MaterialApp, thème, locale
  main.dart           # ouverture de la base + démarrage
  core/
    format/           # montants DZD et dates
    theme/            # thème + contrôleur clair/sombre/auto
    widgets/          # widgets partagés (tuile d'opération…)
  data/               # Drift : tables, requêtes, seed, migrations
  features/
    dashboard/        # solde, résumé du mois, dernières opérations
    transactions/     # liste mensuelle + formulaire 3 modes
    wallets/          # gestion des portefeuilles
    categories/       # gestion des catégories
    savings/          # à venir (phase 2)
    settings/         # réglages
    shell/            # navigation principale
```

## Documentation

- `AGENTS.md` — règles de travail
- `PLAN.md` — phases de développement
- `QUESTIONS.md` — décisions à valider

## Licence

À définir.
