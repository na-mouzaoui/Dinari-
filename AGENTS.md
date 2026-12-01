# AGENTS.md — Règles du projet Dinari

## 1. Style de communication
- Réponses **courtes** et directes. Pas de blabla, pas de résumé inutile.
- Pas d'emoji décoratif, pas de longs préambules.
- Code commenté seulement si nécessaire.
- À la fin de chaque réponse touchant des fichiers : section **Fichiers modifiés**.

## 2. Outils
- **Ne jamais utiliser de MCP** ni de plugin (Postman, design, etc.).
- Pas de skill `api-engineer` ni autres skills liés aux plugins.
- Outils autorisés : lecture/écriture de fichiers, shell local, git.

## 3. Doutes et clarification
- **Toujours demander** quand il y a un doute, une ambiguïté ou un choix technique à trancher.
- Ne jamais décider seul d'un point fonctionnel ou d'architecture.
- Les questions ouvertes sont regroupées dans `QUESTIONS.md`.
- Attendre la validation avant de coder ce qui dépend d'une question non résolue.

## 4. Workflow par phases
- L'app est développée **phase par phase**.
- Phase actuelle : **Phase 0 — Initialisation** (renseignée dans `QUESTIONS.md`).
- Une phase se termine par : code fonctionnel + tests/build OK + validation utilisateur.
- Ne pas démarrer la phase suivante sans accord explicite.

## 5. Git
- **Demander l'autorisation** avant chaque `git commit` et chaque `git push`.
- Message de commit : `type(scope): description courte` (Conventional Commits).
- Jamais de commit/push automatique à la fin d'une phase.
- Ne jamais commiter de secrets (`.env`, clés, tokens).
- Décision utilisateur : **premier commit + push après validation de la phase 1**.

## 6. Technique (validé)
- **Flutter 3.50.1 (stable) + Drift (SQLite)**, 100 % hors ligne.
- **Pas de compte, pas de login, pas de backend, aucun réseau.**
- Cibles : Android + iOS (iOS compilé plus tard sur macOS/CI).
- Package : `com.dinari.app`. App : `Dinari`.
- Données stockées localement uniquement.
- Flutter 3.50 déprécie `package:flutter/material.dart` → utiliser `package:material_ui/material_ui.dart` et `package:cupertino_ui/cupertino_ui.dart`.
- Devise **DZD**, formatage centralisé dans `lib/core/format/money.dart`.
- Règle de normalisation : **tout montant affiché** passe par `formatCents` / `formatCentsPlain` (séparateur de milliers `U+202F`), et **tout champ de saisie de montant** utilise `ThousandsSeparatorInputFormatter`. Aucun montant brut dans l'UI.

## 6bis. Environnement local (Windows)
- Flutter SDK : `E:\dev\flutter` (dans le PATH utilisateur). `JAVA_HOME` et `ANDROID_HOME` définis au niveau utilisateur.
- Le dossier projet contient un `$` (`E:\Projet0\Dinari$`) → `flutter test` échoue dessus.
  Contournement : jonction `E:\Projet0\dinari_test_link` → lancer les tests depuis cette jonction.
- `flutter build apk` fonctionne depuis la jonction.
- Visual Studio C++ manquant : sans impact (pas de cible Windows desktop).

## 7. Qualité
- Avant de clôturer une phase : `analyze`/lint sans erreur, build lancé, code lisible.
- Modèles et migrations SQLite versionnés.
- Pas de dépendance ajoutée sans raison explicite.

## 7bis. Relance obligatoire avant réponse
- Après **chaque modification** (code, dépendances, docs), **relancer l'app avant de répondre**.
- Procédure : `flutter build apk --debug` → `adb install -r` → `adb shell am start -n com.dinari.dinari/.MainActivity` → vérifier qu'aucune erreur n'apparaît dans `logcat`.
- La réponse doit indiquer que l'app a été relancée et si elle démarre correctement.
- Si la relance échoue, le signaler au lieu de répondre comme si tout allait bien.

## 8. Fichiers de référence
- `AGENTS.md` — règles (ce fichier).
- `QUESTIONS.md` — questions ouvertes + choix à valider.
- `README.md` — présentation et démarrage du projet.
