# Kauri — Suivi des dépenses journalières

Application mobile **Flutter** (Android, iOS & Web) conçue pour suivre facilement ses dépenses du quotidien en **FCFA (XOF)** ou en **EUR (€)**.

## Écrans inclus

1. **Accueil (`lib/screens/home_screen.dart`)** — Reste à dépenser du jour, jauge de seuil (vert / ambre / corail), synthèse sur 7 jours, recherche et filtres (texte, catégorie, moyen de paiement) et historique groupé par jour avec suppression par glissement + annulation (*Undo*).
2. **Ajout / Édition rapide (`lib/screens/add_expense_screen.dart`)** — Pavé numérique tactile, raccourcis de montants (`+500`, `+1 000`, `+2 500`, `+5 000` FCFA ou équivalent EUR), grille de 6 catégories, libellé, moyen de paiement (**Espèces**, **MoMo**, **Carte**) et sélecteur de date.
3. **Statistiques (`lib/screens/stats_screen.dart`)** — Bascule **Semaine / Mois**, variation par rapport à la semaine précédente, histogramme interactif avec ligne d'objectif, anneau de répartition par catégorie et part par moyen de paiement.
4. **Budgets & Objectifs (`lib/screens/budgets_screen.dart`)** — Plafond mensuel global avec projection de fin de mois, réglage rapide du plafond journalier, curseurs individuels par catégorie, rappels quotidiens configurables, bascule **FCFA / EUR**, thème **Clair / Sombre / Système**, export CSV dans le presse-papiers et réinitialisation des données.

## Architecture

- `lib/main.dart` — Point d'entrée, initialisation `SharedPreferences` et thème dynamique.
- `lib/app_shell.dart` — Navigation principale (Accueil, Stats, Budgets + bouton central `+`).
- `lib/theme/kauri_theme.dart` — Palette vert émeraude clair/sombre (`KauriColors`).
- `lib/models/expense.dart` — Modèles (`Expense`, `ExpenseCategory`, `PaymentMethod`, `CurrencyCode`) et formatage FR/FCFA/EUR.
- `lib/state/kauri_store.dart` — État central (`ChangeNotifier`), CRUD complet, analytique et persistance locale (`SharedPreferences`).
- `lib/data/seed_data.dart` — Données de démonstration réalistes sur 30 jours.
- `lib/widgets/charts.dart` — Graphiques natifs `CustomPaint` (histogramme interactif et anneau).
- `lib/widgets/common_widgets.dart` — Composants réutilisables (cartes, jauges, badges, lignes de dépense).

## Lancer le projet

```bash
cd kauri_app
flutter pub get
flutter run
```

## Vérifications

```bash
flutter analyze
flutter test
flutter build web      # ou flutter build apk --release
```
