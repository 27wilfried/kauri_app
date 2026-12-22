import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/seed_data.dart';
import '../models/expense.dart';

abstract class KauriStorage {
  Future<String?> read();
  Future<void> write(String value);
}

class SharedPrefsKauriStorage implements KauriStorage {
  static const _storageKey = 'kauri_state_v1';

  SharedPrefsKauriStorage(this._prefs);
  final SharedPreferences _prefs;

  @override
  Future<String?> read() async => _prefs.getString(_storageKey);

  @override
  Future<void> write(String value) async {
    await _prefs.setString(_storageKey, value);
  }
}

class InMemoryKauriStorage implements KauriStorage {
  String? _data;

  @override
  Future<String?> read() async => _data;

  @override
  Future<void> write(String value) async {
    _data = value;
  }
}

class KauriStore extends ChangeNotifier {
  KauriStore({
    required this._storage,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now {
    _initDefaults();
  }

  final KauriStorage _storage;
  final DateTime Function() _clock;

  DateTime get now => _clock();

  bool _loaded = false;
  bool get isLoaded => _loaded;

  List<Expense> _expenses = [];
  List<Expense> get expenses => List.unmodifiable(_expenses);

  Map<ExpenseCategory, int> _categoryBudgetsXof = {};
  int _dailyBudgetXof = 15000;
  int get dailyBudgetXof => _dailyBudgetXof;

  CurrencyCode _currency = CurrencyCode.xof;
  CurrencyCode get currency => _currency;

  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  String _userName = 'Koffi';
  String get userName => _userName;

  bool _reminderEvening = true;
  bool get reminderEvening => _reminderEvening;

  int _reminderHour = 20;
  int get reminderHour => _reminderHour;

  bool _alert80Percent = true;
  bool get alert80Percent => _alert80Percent;

  String get userInitials {
    final parts = _userName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'KA';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  void _initDefaults() {
    _expenses = buildSeedExpenses(now);
    _sortExpenses();
    _categoryBudgetsXof = {
      for (final c in ExpenseCategory.values) c: c.defaultBudgetXof,
    };
  }

  void _sortExpenses() {
    _expenses.sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  Future<void> load() async {
    try {
      final raw = await _storage.read();
      if (raw != null && raw.isNotEmpty) {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        final rawExpenses = (map['expenses'] as List<dynamic>?) ?? const [];
        _expenses = rawExpenses
            .whereType<Map<String, dynamic>>()
            .map(Expense.fromJson)
            .toList();
        _sortExpenses();

        _dailyBudgetXof = (map['dailyBudgetXof'] as num?)?.round() ?? 15000;
        _currency = (map['currency'] as String?) == 'eur'
            ? CurrencyCode.eur
            : CurrencyCode.xof;

        final tm = map['themeMode'] as String?;
        _themeMode = switch (tm) {
          'light' => ThemeMode.light,
          'dark' => ThemeMode.dark,
          _ => ThemeMode.system,
        };

        _userName = (map['userName'] as String?) ?? 'Koffi';
        _reminderEvening = (map['reminderEvening'] as bool?) ?? true;
        _reminderHour = (map['reminderHour'] as num?)?.round() ?? 20;
        _alert80Percent = (map['alert80Percent'] as bool?) ?? true;

        final rawBudgets = map['categoryBudgetsXof'] as Map<String, dynamic>?;
        if (rawBudgets != null) {
          for (final c in ExpenseCategory.values) {
            final v = rawBudgets[c.id];
            if (v is num && v > 0) {
              _categoryBudgetsXof[c] = v.round();
            }
          }
        }
      }
    } catch (_) {
      // Fallback to clean seed data if local payload is corrupted.
      _initDefaults();
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> _persist() async {
    final payload = {
      'expenses': _expenses.map((e) => e.toJson()).toList(),
      'dailyBudgetXof': _dailyBudgetXof,
      'currency': _currency == CurrencyCode.eur ? 'eur' : 'xof',
      'themeMode': switch (_themeMode) {
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
        ThemeMode.system => 'system',
      },
      'userName': _userName,
      'reminderEvening': _reminderEvening,
      'reminderHour': _reminderHour,
      'alert80Percent': _alert80Percent,
      'categoryBudgetsXof': {
        for (final entry in _categoryBudgetsXof.entries)
          entry.key.id: entry.value,
      },
    };
    await _storage.write(jsonEncode(payload));
  }

  // ---- CRUD Expenses ----

  Future<Expense> addExpense({
    required String label,
    required ExpenseCategory category,
    required int amountXof,
    required PaymentMethod payment,
    DateTime? timestamp,
  }) async {
    final expense = Expense(
      id: 'exp-${now.microsecondsSinceEpoch}-${_expenses.length}',
      label: label.trim().isEmpty ? category.label : label.trim(),
      category: category,
      amountXof: amountXof,
      payment: payment,
      timestamp: timestamp ?? now,
    );
    _expenses.insert(0, expense);
    _sortExpenses();
    notifyListeners();
    await _persist();
    return expense;
  }

  Future<void> updateExpense(Expense updated) async {
    final idx = _expenses.indexWhere((e) => e.id == updated.id);
    if (idx == -1) return;
    _expenses[idx] = updated;
    _sortExpenses();
    notifyListeners();
    await _persist();
  }

  Future<void> deleteExpense(String id) async {
    _expenses.removeWhere((e) => e.id == id);
    notifyListeners();
    await _persist();
  }

  Future<void> restoreExpense(Expense expense) async {
    if (_expenses.any((e) => e.id == expense.id)) return;
    _expenses.add(expense);
    _sortExpenses();
    notifyListeners();
    await _persist();
  }

  Future<void> clearAllExpenses() async {
    _expenses.clear();
    notifyListeners();
    await _persist();
  }

  Future<void> restoreSeedData() async {
    _initDefaults();
    notifyListeners();
    await _persist();
  }

  // ---- Budgets & Preferences ----

  int budgetForCategory(ExpenseCategory cat) =>
      _categoryBudgetsXof[cat] ?? cat.defaultBudgetXof;

  int get totalMonthlyBudgetXof =>
      ExpenseCategory.values.fold(0, (s, c) => s + budgetForCategory(c));

  Future<void> setDailyBudget(int valueXof) async {
    _dailyBudgetXof = valueXof.clamp(1000, 500000);
    notifyListeners();
    await _persist();
  }

  Future<void> setCategoryBudget(ExpenseCategory cat, int valueXof) async {
    _categoryBudgetsXof[cat] = valueXof.clamp(5000, 1000000);
    notifyListeners();
    await _persist();
  }

  Future<void> setCurrency(CurrencyCode code) async {
    if (_currency == code) return;
    _currency = code;
    notifyListeners();
    await _persist();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    await _persist();
  }

  Future<void> setUserName(String name) async {
    final clean = name.trim();
    if (clean.isEmpty) return;
    _userName = clean;
    notifyListeners();
    await _persist();
  }

  Future<void> setReminderEvening(bool value) async {
    _reminderEvening = value;
    notifyListeners();
    await _persist();
  }

  Future<void> setReminderHour(int hour) async {
    _reminderHour = hour.clamp(6, 23);
    notifyListeners();
    await _persist();
  }

  Future<void> setAlert80Percent(bool value) async {
    _alert80Percent = value;
    notifyListeners();
    await _persist();
  }

  // ---- Analytics & Queries ----

  List<Expense> get todayExpenses {
    final ref = now;
    return _expenses.where((e) => KauriFormat.isSameDay(e.timestamp, ref)).toList();
  }

  int get todayTotalXof =>
      todayExpenses.fold(0, (s, e) => s + e.amountXof);

  int get todayRemainingXof => _dailyBudgetXof - todayTotalXof;

  double get todayRatio =>
      _dailyBudgetXof > 0 ? todayTotalXof / _dailyBudgetXof : 1.0;

  List<Expense> expensesInLastDays(int days) {
    final today = KauriFormat.dateOnly(now);
    final start = today.subtract(Duration(days: days - 1));
    final end = today.add(const Duration(days: 1));
    return _expenses
        .where((e) => !e.timestamp.isBefore(start) && e.timestamp.isBefore(end))
        .toList();
  }

  List<Expense> expensesInPreviousWindow(int days) {
    final today = KauriFormat.dateOnly(now);
    final end = today.subtract(Duration(days: days - 1));
    final start = end.subtract(Duration(days: days));
    return _expenses
        .where((e) => !e.timestamp.isBefore(start) && e.timestamp.isBefore(end))
        .toList();
  }

  int get weekTotalXof =>
      expensesInLastDays(7).fold(0, (s, e) => s + e.amountXof);

  int get dailyAverage7dXof => (weekTotalXof / 7).round();

  int get weekDeltaPercent {
    final prev = expensesInPreviousWindow(7).fold(0, (s, e) => s + e.amountXof);
    if (prev == 0) return 0;
    return (((weekTotalXof - prev) / prev) * 100).round();
  }

  int get monthTotalXof {
    final ref = now;
    return _expenses
        .where((e) => e.timestamp.year == ref.year && e.timestamp.month == ref.month)
        .fold(0, (s, e) => s + e.amountXof);
  }

  int get projectedMonthXof {
    final ref = now;
    final daysElapsed = ref.day.clamp(1, 31);
    final daysInMonth = DateTime(ref.year, ref.month + 1, 0).day;
    return ((monthTotalXof / daysElapsed) * daysInMonth).round();
  }

  int monthSpendForCategory(ExpenseCategory cat) {
    final ref = now;
    return _expenses
        .where((e) =>
            e.category == cat &&
            e.timestamp.year == ref.year &&
            e.timestamp.month == ref.month)
        .fold(0, (s, e) => s + e.amountXof);
  }

  List<BarPoint> last7DaysSeries() {
    final today = KauriFormat.dateOnly(now);
    return List.generate(7, (i) {
      final day = today.subtract(Duration(days: 6 - i));
      final matches =
          _expenses.where((e) => KauriFormat.isSameDay(e.timestamp, day)).toList();
      final total = matches.fold(0, (s, e) => s + e.amountXof);
      return BarPoint(
        label: KauriFormat.weekdayShort(day),
        fullLabel: KauriFormat.daySectionLabel(day, now),
        amountXof: total,
        count: matches.length,
      );
    });
  }

  List<BarPoint> last4WeeksSeries() {
    final today = KauriFormat.dateOnly(now);
    return List.generate(4, (i) {
      final weeksAgo = 3 - i;
      final end = today.add(const Duration(days: 1)).subtract(Duration(days: weeksAgo * 7));
      final start = end.subtract(const Duration(days: 7));
      final matches = _expenses
          .where((e) => !e.timestamp.isBefore(start) && e.timestamp.isBefore(end))
          .toList();
      final total = matches.fold(0, (s, e) => s + e.amountXof);
      final label = 'S${i + 1}';
      return BarPoint(
        label: label,
        fullLabel: weeksAgo == 0 ? 'Cette semaine' : 'Il y a $weeksAgo sem.',
        amountXof: total,
        count: matches.length,
      );
    });
  }

  Map<ExpenseCategory, int> categoryTotals({required bool isWeek}) {
    final ref = now;
    final items = isWeek
        ? expensesInLastDays(7)
        : _expenses
            .where((e) =>
                e.timestamp.year == ref.year && e.timestamp.month == ref.month)
            .toList();
    final map = <ExpenseCategory, int>{
      for (final c in ExpenseCategory.values) c: 0,
    };
    for (final e in items) {
      map[e.category] = (map[e.category] ?? 0) + e.amountXof;
    }
    return map;
  }

  Map<PaymentMethod, int> paymentTotals({required bool isWeek}) {
    final ref = now;
    final items = isWeek
        ? expensesInLastDays(7)
        : _expenses
            .where((e) =>
                e.timestamp.year == ref.year && e.timestamp.month == ref.month)
            .toList();
    final map = <PaymentMethod, int>{
      for (final p in PaymentMethod.values) p: 0,
    };
    for (final e in items) {
      map[e.payment] = (map[e.payment] ?? 0) + e.amountXof;
    }
    return map;
  }

  List<Expense> filterExpenses({
    String query = '',
    ExpenseCategory? category,
    PaymentMethod? payment,
  }) {
    final q = query.trim().toLowerCase();
    return _expenses.where((e) {
      if (category != null && e.category != category) return false;
      if (payment != null && e.payment != payment) return false;
      if (q.isNotEmpty) {
        final hay = '${e.label} ${e.category.label} ${e.payment.label}'.toLowerCase();
        if (!hay.contains(q)) return false;
      }
      return true;
    }).toList();
  }

  String toCsv() {
    final buffer = StringBuffer()
      ..writeln('Date,Libellé,Catégorie,Moyen de paiement,Montant (FCFA)');
    for (final e in _expenses) {
      final safeLabel = e.label.replaceAll('"', '""');
      buffer.writeln(
        '${KauriFormat.shortCsvDate(e.timestamp)},"$safeLabel",${e.category.label},${e.payment.label},${e.amountXof}',
      );
    }
    return buffer.toString();
  }
}
