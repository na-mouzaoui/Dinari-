# QUESTIONS.md — Décisions à valider

Légende : `[ ]` ouvert · `[x]` validé · `[~]` à confirmer.

## Phase 0 — Initialisation

- [x] **Q1. Technologie** → **Flutter 3.50.1 + Drift (SQLite)**, hors ligne.
- [x] **Q2. Cible** → **Android + iOS** (iOS compilé plus tard sur macOS/CI).
- [x] **Q3. Plateforme de développement** → Windows, **appareil physique + émulateur Android**.
- [x] **Q19. Nom et identifiant d'app** → `Dinari`, package **`com.dinari.app`**.
- [x] **Q20. Dépôt Git** → local + remote privé `https://github.com/na-mouzaoui/Dinari-.git`.
  `gh` non installé → push manuel / PAT à confirmer au premier push.

## Phase 1 — Socle fonctionnel

- [x] **Q4. Devise** → **DZD** (dinar algérien), affichage `1 234,56 DA`, sans conversion.
- [x] **Q5. Catégories** → **Défaut + personnalisées**. Défauts : Alimentation, Transport, Logement, Factures, Santé, Éducation, Loisirs, Habillement, Famille, Autres / Revenus : Salaire, Prime, Vente, Aide, Autres. Personnalisées renommables/supprimables si non utilisées.
- [x] **Q6. Compte utilisateur** → **Aucun** : app locale, sans login ni réseau.
- [x] **Q6b. Portefeuilles internes** → **2 par défaut** : Espèces, Banque (solde initial 0), modifiables + virements internes. Mobile money supprimé à la demande.
- [x] **Q7. Épargne** → **Objectifs d'épargne** (nom, montant cible, échéance facultative, versements, progression).
  Versements et retraits passent par un portefeuille : l'argent est réellement mis de côté. Plusieurs objectifs en parallèle.
- [x] **Q8. Récurrents** → **Oui dès la V1** : règles avec nom + note séparés, fréquences quotidien/hebdo/mensuel/annuel, génération à l'ouverture, pause possible.
- [x] **Q23. Saisie** → **un écran + 3 modes** (Dépense / Revenu / Virement).

## Phase 2 — Suivi et analyse

- [x] **Q9. Budgets** → **Oui en V1**. Méthodes prédéfinies (50/30/20, 70/20/10, 80/20) et personnalisée ; groupes Besoins/Envies ; parts par catégorie avec alerte bloquante si la somme ≠ 100 % ; calcul sur les revenus du mois.
- [ ] **Q10. Rapports** — priorité des graphiques ?
  Proposition : dépenses par catégorie, revenus vs dépenses par mois, évolution du solde.
- [ ] **Q11. Période d'analyse** — mois calendaire seul, ou aussi année / plage libre ?

## Phase 3 — Données et sécurité

- [x] **Q12. Sauvegarde** → **reportée après la V1** (export/import JSON). À rappeler.
- [~] **Q13. Sécurité** — verrouillage PIN / biométrie ? (décision plus tard)
- [ ] **Q14. Pièces jointes** — photos de reçus sur les transactions ?

## Phase 4 — Confort

- [~] **Q15. Notifications** — rappels de saisie, échéances, budgets ? (décision plus tard)
- [ ] **Q16. Recherche & filtres** — date, catégorie, portefeuille, montant, texte ?
- [ ] **Q17. Import bancaire** — import CSV de relevés ?
- [~] **Q18. Langue & thème** → **clair + sombre + système** validé ; langue **français seul** à confirmer.

## Technique

- [ ] **Q21. Tests** — unitaires logique métier seulement, ou aussi tests de widgets ?
- [ ] **Q22. Design** — style visuel (sobre / coloré / finance pro) et référence éventuelle ?
