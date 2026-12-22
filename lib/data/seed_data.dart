import '../models/expense.dart';

List<Expense> buildSeedExpenses(DateTime now) {
  DateTime at(int daysAgo, int hour, int minute) {
    final base = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: daysAgo));
    return DateTime(base.year, base.month, base.day, hour, minute);
  }

  return [
    // Aujourd'hui
    Expense(
      id: 'seed-1',
      label: 'Déjeuner au maquis',
      category: ExpenseCategory.food,
      amountXof: 2500,
      payment: PaymentMethod.cash,
      timestamp: at(0, 12, 40),
    ),
    Expense(
      id: 'seed-2',
      label: 'Forfait Internet 5 Go',
      category: ExpenseCategory.internet,
      amountXof: 2000,
      payment: PaymentMethod.momo,
      timestamp: at(0, 9, 5),
    ),
    Expense(
      id: 'seed-3',
      label: 'Zémidjan bureau',
      category: ExpenseCategory.transport,
      amountXof: 800,
      payment: PaymentMethod.cash,
      timestamp: at(0, 8, 15),
    ),
    Expense(
      id: 'seed-4',
      label: 'Fruits & légumes marché',
      category: ExpenseCategory.groceries,
      amountXof: 1200,
      payment: PaymentMethod.cash,
      timestamp: at(0, 17, 20),
    ),

    // Semaine en cours (J-1 à J-6)
    Expense(
      id: 'seed-5',
      label: 'Supermarché de la semaine',
      category: ExpenseCategory.groceries,
      amountXof: 14500,
      payment: PaymentMethod.card,
      timestamp: at(1, 18, 10),
    ),
    Expense(
      id: 'seed-6',
      label: 'Dîner entre amis',
      category: ExpenseCategory.leisure,
      amountXof: 8500,
      payment: PaymentMethod.momo,
      timestamp: at(2, 20, 45),
    ),
    Expense(
      id: 'seed-7',
      label: 'Pharmacie vitamines',
      category: ExpenseCategory.health,
      amountXof: 6500,
      payment: PaymentMethod.momo,
      timestamp: at(2, 11, 30),
    ),
    Expense(
      id: 'seed-8',
      label: 'Essence & course taxi',
      category: ExpenseCategory.transport,
      amountXof: 4500,
      payment: PaymentMethod.cash,
      timestamp: at(3, 7, 50),
    ),
    Expense(
      id: 'seed-9',
      label: 'Petit-déjeuner & café',
      category: ExpenseCategory.food,
      amountXof: 1800,
      payment: PaymentMethod.cash,
      timestamp: at(4, 8, 5),
    ),
    Expense(
      id: 'seed-10',
      label: 'Livraison dîner',
      category: ExpenseCategory.food,
      amountXof: 4200,
      payment: PaymentMethod.momo,
      timestamp: at(5, 19, 30),
    ),
    Expense(
      id: 'seed-11',
      label: 'Marché hebdomadaire',
      category: ExpenseCategory.groceries,
      amountXof: 9800,
      payment: PaymentMethod.cash,
      timestamp: at(6, 10, 15),
    ),
    Expense(
      id: 'seed-12',
      label: 'Transport aller-retour',
      category: ExpenseCategory.transport,
      amountXof: 1600,
      payment: PaymentMethod.cash,
      timestamp: at(6, 9, 10),
    ),

    // Plus tôt dans le mois (J-8 à J-24)
    Expense(
      id: 'seed-13',
      label: 'Courses familiales',
      category: ExpenseCategory.groceries,
      amountXof: 26000,
      payment: PaymentMethod.card,
      timestamp: at(9, 16, 20),
    ),
    Expense(
      id: 'seed-14',
      label: 'Abonnement fibre & mobile',
      category: ExpenseCategory.internet,
      amountXof: 12000,
      payment: PaymentMethod.momo,
      timestamp: at(11, 10, 0),
    ),
    Expense(
      id: 'seed-15',
      label: 'Sortie cinéma & collation',
      category: ExpenseCategory.leisure,
      amountXof: 11000,
      payment: PaymentMethod.momo,
      timestamp: at(13, 19, 40),
    ),
    Expense(
      id: 'seed-16',
      label: 'Plein carburant',
      category: ExpenseCategory.transport,
      amountXof: 18500,
      payment: PaymentMethod.cash,
      timestamp: at(15, 8, 30),
    ),
    Expense(
      id: 'seed-17',
      label: 'Repas de midi (semaine)',
      category: ExpenseCategory.food,
      amountXof: 19500,
      payment: PaymentMethod.cash,
      timestamp: at(18, 13, 0),
    ),
    Expense(
      id: 'seed-18',
      label: 'Consultation médicale',
      category: ExpenseCategory.health,
      amountXof: 8000,
      payment: PaymentMethod.cash,
      timestamp: at(21, 11, 0),
    ),
    Expense(
      id: 'seed-19',
      label: 'Epicerie & riz 25kg',
      category: ExpenseCategory.groceries,
      amountXof: 22500,
      payment: PaymentMethod.card,
      timestamp: at(23, 15, 45),
    ),
  ];
}
