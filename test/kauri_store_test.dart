import 'package:flutter_test/flutter_test.dart';
import 'package:kauri_app/models/expense.dart';
import 'package:kauri_app/state/kauri_store.dart';

void main() {
  final fixedNow = DateTime(2026, 12, 22, 14, 30);

  KauriStore createStore() => KauriStore(
        storage: InMemoryKauriStorage(),
        clock: () => fixedNow,
      );

  test('loads realistic seed data and computes today totals', () async {
    final store = createStore();
    expect(store.todayExpenses.length, 4);
    expect(store.todayTotalXof, 6500);
    expect(store.todayRemainingXof, 8500);
  });

  test('adds, updates, deletes, and restores expenses with persistence', () async {
    final storage = InMemoryKauriStorage();
    final store = KauriStore(storage: storage, clock: () => fixedNow);

    final added = await store.addExpense(
      label: 'Café glacé',
      category: ExpenseCategory.food,
      amountXof: 1500,
      payment: PaymentMethod.momo,
    );
    expect(store.todayTotalXof, 8000);

    await store.updateExpense(added.copyWith(amountXof: 2500, label: 'Brunch'));
    expect(store.todayTotalXof, 9000);

    // Reload from same storage verifies persistence
    final reloaded = KauriStore(storage: storage, clock: () => fixedNow);
    await reloaded.load();
    expect(reloaded.todayTotalXof, 9000);
    expect(reloaded.expenses.any((e) => e.label == 'Brunch'), isTrue);

    await reloaded.deleteExpense(added.id);
    expect(reloaded.todayTotalXof, 6500);

    await reloaded.restoreExpense(added.copyWith(amountXof: 2500, label: 'Brunch'));
    expect(reloaded.todayTotalXof, 9000);
  });

  test('filters by query, category, and payment method', () async {
    final store = createStore();
    final byCat = store.filterExpenses(category: ExpenseCategory.internet);
    expect(byCat, isNotEmpty);
    expect(byCat.every((e) => e.category == ExpenseCategory.internet), isTrue);

    final byQuery = store.filterExpenses(query: 'maquis');
    expect(byQuery.length, 1);
    expect(byQuery.first.amountXof, 2500);

    final byPay = store.filterExpenses(payment: PaymentMethod.card);
    expect(byPay, isNotEmpty);
    expect(byPay.every((e) => e.payment == PaymentMethod.card), isTrue);
  });

  test('formats amounts properly in XOF and EUR', () {
    expect(KauriFormat.formatAmount(12500, CurrencyCode.xof), '12\u202F500 FCFA');
    expect(KauriFormat.formatAmount(6550, CurrencyCode.eur), '10,00 €');
  });

  test('exports expenses as valid CSV with header', () {
    final store = createStore();
    final csv = store.toCsv();
    expect(csv, startsWith('Date,Libellé,Catégorie,Moyen de paiement,Montant (FCFA)'));
    expect(csv, contains('Déjeuner au maquis'));
  });
}
