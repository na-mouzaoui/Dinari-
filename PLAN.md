# PLAN.md — Phases de développement

Chaque phase : code + `flutter analyze` propre + build lancé + validation utilisateur → puis accord pour commit/push.

## Phase 0 — Initialisation ✅
- Installation Flutter SDK, vérification `flutter doctor`
- Projet `dinari` (`com.dinari.app`), Android + iOS
- Git local + remote `na-mouzaoui/Dinari-`
- Thème clair/sombre/système, navigation de base, écrans vides
- Drift : base SQLite, `schemaVersion 1`, migration initiale
- Devise **DZD** centralisée

## Phase 1 — Socle financier ✅
- Portefeuilles multiples (espèces, banque) + virements internes
- Catégories par défaut (DZD) + création/modification
- Transactions revenus / dépenses / virements, avec nom facultatif
- Solde par portefeuille et solde global
- Liste des transactions (tri par date, mois courant)

## Phase 2 — Épargne ✅
- Objectifs d'épargne : nom, montant cible, échéance facultative
- Versements / retraits depuis un portefeuille (le solde du portefeuille baisse/monte)
- Progression (%, reste à atteindre), objectif atteint signalé
- Historique des mouvements, suppression d'un mouvement
- Total épargné sur l'accueil

## Phase 3 — Récurrents ✅
- Règles récurrentes (dépense, revenu, virement) : nom, montant, portefeuille, catégorie, note
- Fréquences : quotidien, hebdomadaire, mensuel, annuel
- Génération automatique des échéances dues à l'ouverture de l'app
- Pause / reprise via un interrupteur, modification, suppression
- Les opérations déjà générées sont conservées

## Phase 4 — Budgets
- Budget mensuel par catégorie
- Jauge de consommation, dépassement signalé (80 % / 100 %)
- Copie du budget du mois précédent

## Phase 5 — Rapports
- Dépenses par catégorie (camembert)
- Revenus vs dépenses par mois (barres)
- Évolution du solde
- Filtres de période (mois, année, plage libre)

## Phase 6 — Confort et finitions
- Recherche et filtres avancés
- Export / import JSON (reporté — à rappeler)
- Verrouillage PIN / biométrie (à décider)
- Notifications de rappel (à décider)
- Icône, splash, page « À propos »

## Reporté
- Sauvegarde export/import JSON → à rappeler après la V1
- Build iOS sur macOS ou CI
- Synchronisation cloud (non prévue)
