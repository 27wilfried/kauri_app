import 'package:flutter_test/flutter_test.dart';
import 'package:kauri_app/main.dart';
import 'package:kauri_app/state/kauri_store.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('navigates across all 4 screens and adds an expense', (tester) async {
    final store = KauriStore(
      storage: InMemoryKauriStorage(),
      clock: () => DateTime(2026, 12, 22, 14, 30),
    );
    await store.load();

    await tester.pumpWidget(KauriApp(store: store));
    await tester.pumpAndSettle();

    // Screen 1: Home
    expect(find.text("Reste pour aujourd'hui"), findsOneWidget);
    expect(find.text('8\u202F500 FCFA'), findsOneWidget);

    // Screen 2: Open Quick Add modal and save +1 000 FCFA
    await tester.tap(find.byKey(const ValueKey('fab-add-expense')));
    await tester.pumpAndSettle();
    expect(find.text('Nouvelle dépense'), findsOneWidget);

    await tester.tap(find.text('+1 000'));
    await tester.pump();
    await tester.tap(find.text('Enregistrer la dépense'));
    await tester.pumpAndSettle();

    // Back on Home with updated remaining balance (8 500 - 1 000 = 7 500 FCFA)
    expect(find.text('7\u202F500 FCFA'), findsOneWidget);

    // Screen 3: Stats
    await tester.tap(find.text('Stats'));
    await tester.pumpAndSettle();
    expect(find.text('Statistiques'), findsOneWidget);
    expect(find.text('Répartition par catégorie'), findsOneWidget);

    // Toggle Month
    await tester.tap(find.text('Mois'));
    await tester.pumpAndSettle();
    expect(find.text('Dépenses par semaine'), findsOneWidget);

    // Screen 4: Budgets
    await tester.tap(find.text('Budgets'));
    await tester.pumpAndSettle();
    expect(find.text('Budgets & Objectifs'), findsOneWidget);
    expect(find.text('Budget mensuel global'), findsOneWidget);
  });
}
