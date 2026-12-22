import 'package:material_ui/material_ui.dart';

const double kXofPerEur = 655.0;

enum CurrencyCode {
  xof('FCFA', 'FCFA'),
  eur('EUR', '€');

  const CurrencyCode(this.label, this.symbol);
  final String label;
  final String symbol;
}

enum PaymentMethod {
  cash('cash', 'Espèces', Icons.payments_outlined),
  momo('momo', 'MoMo', Icons.phone_android_rounded),
  card('card', 'Carte', Icons.credit_card_outlined);

  const PaymentMethod(this.id, this.label, this.icon);
  final String id;
  final String label;
  final IconData icon;

  static PaymentMethod fromId(String id) {
    return PaymentMethod.values.firstWhere(
      (p) => p.id == id,
      orElse: () => PaymentMethod.cash,
    );
  }
}

enum ExpenseCategory {
  food(
    id: 'food',
    label: 'Repas',
    icon: Icons.restaurant_outlined,
    color: Color(0xFF0F6B54),
    bgLight: Color(0xFFE3F1EC),
    bgDark: Color(0xFF17342B),
    defaultBudgetXof: 85000,
  ),
  transport(
    id: 'transport',
    label: 'Transport',
    icon: Icons.directions_bike_outlined,
    color: Color(0xFF2B6CB0),
    bgLight: Color(0xFFE6F0FA),
    bgDark: Color(0xFF182A3D),
    defaultBudgetXof: 45000,
  ),
  groceries(
    id: 'groceries',
    label: 'Courses',
    icon: Icons.shopping_bag_outlined,
    color: Color(0xFFB86E14),
    bgLight: Color(0xFFFCF2E3),
    bgDark: Color(0xFF332717),
    defaultBudgetXof: 110000,
  ),
  internet(
    id: 'internet',
    label: 'Tel / Web',
    icon: Icons.wifi_rounded,
    color: Color(0xFF5A5FD6),
    bgLight: Color(0xFFECECFD),
    bgDark: Color(0xFF21223F),
    defaultBudgetXof: 20000,
  ),
  health(
    id: 'health',
    label: 'Santé',
    icon: Icons.favorite_outline_rounded,
    color: Color(0xFFB93B35),
    bgLight: Color(0xFFFBEAE9),
    bgDark: Color(0xFF361E1D),
    defaultBudgetXof: 30000,
  ),
  leisure(
    id: 'leisure',
    label: 'Loisirs',
    icon: Icons.star_outline_rounded,
    color: Color(0xFF0E7E8B),
    bgLight: Color(0xFFE2F3F5),
    bgDark: Color(0xFF163136),
    defaultBudgetXof: 40000,
  );

  const ExpenseCategory({
    required this.id,
    required this.label,
    required this.icon,
    required this.color,
    required this.bgLight,
    required this.bgDark,
    required this.defaultBudgetXof,
  });

  final String id;
  final String label;
  final IconData icon;
  final Color color;
  final Color bgLight;
  final Color bgDark;
  final int defaultBudgetXof;

  Color chipBackground(bool isDark) => isDark ? bgDark : bgLight;

  static ExpenseCategory fromId(String id) {
    return ExpenseCategory.values.firstWhere(
      (c) => c.id == id,
      orElse: () => ExpenseCategory.food,
    );
  }
}

@immutable
class Expense {
  const Expense({
    required this.id,
    required this.label,
    required this.category,
    required this.amountXof,
    required this.payment,
    required this.timestamp,
  });

  final String id;
  final String label;
  final ExpenseCategory category;
  final int amountXof;
  final PaymentMethod payment;
  final DateTime timestamp;

  Expense copyWith({
    String? id,
    String? label,
    ExpenseCategory? category,
    int? amountXof,
    PaymentMethod? payment,
    DateTime? timestamp,
  }) {
    return Expense(
      id: id ?? this.id,
      label: label ?? this.label,
      category: category ?? this.category,
      amountXof: amountXof ?? this.amountXof,
      payment: payment ?? this.payment,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'label': label,
    'category': category.id,
    'amountXof': amountXof,
    'payment': payment.id,
    'timestamp': timestamp.toIso8601String(),
  };

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'] as String,
      label: (json['label'] as String?) ?? '',
      category: ExpenseCategory.fromId((json['category'] as String?) ?? 'food'),
      amountXof: (json['amountXof'] as num?)?.round() ?? 0,
      payment: PaymentMethod.fromId((json['payment'] as String?) ?? 'cash'),
      timestamp: DateTime.tryParse((json['timestamp'] as String?) ?? '') ??
          DateTime.now(),
    );
  }
}

@immutable
class BarPoint {
  const BarPoint({
    required this.label,
    required this.fullLabel,
    required this.amountXof,
    required this.count,
  });

  final String label;
  final String fullLabel;
  final int amountXof;
  final int count;
}

class KauriFormat {
  static String formatAmount(
    int amountXof,
    CurrencyCode currency, {
    bool compact = false,
    bool showSign = false,
  }) {
    final absXof = amountXof.abs();
    final sign = amountXof < 0
        ? '-'
        : (showSign && amountXof > 0 ? '+' : '');

    if (currency == CurrencyCode.xof) {
      final raw = absXof.toString();
      final grouped = raw.replaceAllMapped(
        RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
        (m) => '${m[1]}\u202F',
      );
      return compact ? '$sign$grouped' : '$sign$grouped FCFA';
    }

    final eur = absXof / kXofPerEur;
    final formatted = eur >= 100
        ? eur.toStringAsFixed(0)
        : eur.toStringAsFixed(2).replaceAll('.', ',');
    return compact ? '$sign$formatted€' : '$sign$formatted €';
  }

  static String formatTime(DateTime dt) {
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  static const _weekdaysShort = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];
  static const _monthsShort = [
    'janv.', 'févr.', 'mars', 'avr.', 'mai', 'juin',
    'juil.', 'août', 'sept.', 'oct.', 'nov.', 'déc.'
  ];
  static const _monthsFull = [
    'Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin',
    'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre'
  ];

  static String weekdayShort(DateTime dt) => _weekdaysShort[dt.weekday - 1];

  static String monthFull(DateTime dt) => _monthsFull[dt.month - 1];

  static String headerDate(DateTime dt) {
    final w = weekdayShort(dt);
    final m = _monthsShort[dt.month - 1];
    return '$w. ${dt.day} $m';
  }

  static String daySectionLabel(DateTime dt, DateTime now) {
    if (isSameDay(dt, now)) return "Aujourd'hui";
    final yesterday = DateTime(now.year, now.month, now.day)
        .subtract(const Duration(days: 1));
    if (isSameDay(dt, yesterday)) return 'Hier';
    final w = weekdayShort(dt);
    final m = _monthsShort[dt.month - 1];
    return '$w. ${dt.day} $m';
  }

  static String shortCsvDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d ${formatTime(dt)}';
  }

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static DateTime dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);
}
