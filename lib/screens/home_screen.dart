import 'package:material_ui/material_ui.dart';

import '../models/expense.dart';
import '../state/kauri_store.dart';
import '../theme/kauri_theme.dart';
import '../widgets/common_widgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.store,
    required this.onAddExpense,
    required this.onEditExpense,
    required this.onOpenStats,
    required this.onOpenBudgets,
  });

  final KauriStore store;
  final VoidCallback onAddExpense;
  final ValueChanged<Expense> onEditExpense;
  final VoidCallback onOpenStats;
  final VoidCallback onOpenBudgets;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _searching = false;
  final _searchCtrl = TextEditingController();
  ExpenseCategory? _catFilter;
  PaymentMethod? _payFilter;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _confirmDelete(BuildContext context, Expense expense) {
    final store = widget.store;
    store.deleteExpense(expense.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('« ${expense.label} » supprimée'),
          action: SnackBarAction(
            label: 'Annuler',
            onPressed: () => store.restoreExpense(expense),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final k = context.kauri;
    final store = widget.store;
    final now = store.now;
    final spent = store.todayTotalXof;
    final budget = store.dailyBudgetXof;
    final remaining = store.todayRemainingXof;
    final ratio = store.todayRatio;
    final statusColor = k.statusColor(ratio);
    final statusSoft = k.statusSoftColor(ratio);

    final hasFilters =
        _searchCtrl.text.trim().isNotEmpty || _catFilter != null || _payFilter != null;

    final displayedExpenses = _searching || hasFilters
        ? store.filterExpenses(
            query: _searchCtrl.text,
            category: _catFilter,
            payment: _payFilter,
          )
        : store.expensesInLastDays(7);

    // Group by calendar day
    final grouped = <DateTime, List<Expense>>{};
    for (final e in displayedExpenses) {
      final d = KauriFormat.dateOnly(e.timestamp);
      grouped.putIfAbsent(d, () => []).add(e);
    }
    final sortedDays = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 100),
            sliver: SliverList.list(
              children: [
                // Header
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            KauriFormat.headerDate(now),
                            style: TextStyle(color: k.muted, fontSize: 13),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Bonjour, ${store.userName}',
                            style: TextStyle(
                              color: k.text,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Rechercher',
                      onPressed: () {
                        setState(() {
                          _searching = !_searching;
                          if (!_searching) {
                            _searchCtrl.clear();
                            _catFilter = null;
                            _payFilter = null;
                          }
                        });
                      },
                      style: IconButton.styleFrom(
                        backgroundColor: _searching ? k.accentSoft : k.surface,
                        foregroundColor: _searching ? k.accent : k.text,
                        side: BorderSide(color: k.border),
                      ),
                      icon: Icon(_searching ? Icons.close_rounded : Icons.search_rounded),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: widget.onOpenBudgets,
                      child: CircleAvatar(
                        radius: 20,
                        backgroundColor: k.accentSoft,
                        child: Text(
                          store.userInitials,
                          style: TextStyle(
                            color: k.accent,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                // Expandable search & filter panel
                if (_searching) ...[
                  const SizedBox(height: 14),
                  TextField(
                    controller: _searchCtrl,
                    autofocus: true,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Rechercher un libellé, une catégorie...',
                      prefixIcon: Icon(Icons.search_rounded, color: k.muted, size: 20),
                      suffixIcon: hasFilters
                          ? IconButton(
                              onPressed: () => setState(() {
                                _searchCtrl.clear();
                                _catFilter = null;
                                _payFilter = null;
                              }),
                              icon: const Icon(Icons.clear_rounded, size: 18),
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final c in ExpenseCategory.values)
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: FilterChip(
                              selected: _catFilter == c,
                              label: Text(c.label),
                              selectedColor: c.chipBackground(context.isDarkMode),
                              checkmarkColor: c.color,
                              labelStyle: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: _catFilter == c ? c.color : k.text,
                              ),
                              side: BorderSide(
                                color: _catFilter == c ? c.color : k.border,
                              ),
                              onSelected: (val) =>
                                  setState(() => _catFilter = val ? c : null),
                            ),
                          ),
                        for (final p in PaymentMethod.values)
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: FilterChip(
                              selected: _payFilter == p,
                              label: Text(p.label),
                              selectedColor: k.accentSoft,
                              checkmarkColor: k.accent,
                              labelStyle: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: _payFilter == p ? k.accent : k.text,
                              ),
                              side: BorderSide(
                                color: _payFilter == p ? k.accent : k.border,
                              ),
                              onSelected: (val) =>
                                  setState(() => _payFilter = val ? p : null),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 18),

                // Hero Daily Budget Card
                KauriCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Reste pour aujourd'hui",
                            style: TextStyle(
                              color: k.muted,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          StatusPill(
                            label: remaining >= 0
                                ? k.statusLabel(ratio)
                                : 'Budget dépassé',
                            foreground: statusColor,
                            background: statusSoft,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        remaining >= 0
                            ? KauriFormat.formatAmount(remaining, store.currency)
                            : '-${KauriFormat.formatAmount(remaining.abs(), store.currency)}',
                        style: TextStyle(
                          color: remaining >= 0 ? k.text : k.danger,
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.6,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 14),
                      BudgetProgressBar(ratio: ratio, color: statusColor, height: 10),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          RichText(
                            text: TextSpan(
                              style: TextStyle(color: k.muted, fontSize: 12),
                              children: [
                                const TextSpan(text: 'Dépensé : '),
                                TextSpan(
                                  text: KauriFormat.formatAmount(spent, store.currency),
                                  style: TextStyle(
                                    color: k.text,
                                    fontWeight: FontWeight.w700,
                                    fontFeatures: const [FontFeature.tabularFigures()],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            'Sur ${KauriFormat.formatAmount(budget, store.currency, compact: store.currency == CurrencyCode.xof)}',
                            style: TextStyle(
                              color: k.muted,
                              fontSize: 12,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Quick metrics
                Row(
                  children: [
                    Expanded(
                      child: KauriCard(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        onTap: widget.onOpenStats,
                        borderRadius: 16,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '7 derniers jours',
                              style: TextStyle(color: k.muted, fontSize: 12),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              KauriFormat.formatAmount(store.weekTotalXof, store.currency),
                              style: TextStyle(
                                color: k.text,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: KauriCard(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        onTap: widget.onOpenStats,
                        borderRadius: 16,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Moyenne / jour',
                              style: TextStyle(color: k.muted, fontSize: 12),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              KauriFormat.formatAmount(
                                  store.dailyAverage7dXof, store.currency),
                              style: TextStyle(
                                color: k.text,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 22),

                SectionHeader(
                  title: hasFilters
                      ? 'Résultats (${displayedExpenses.length})'
                      : 'Dépenses récentes',
                  trailing: TextButton(
                    onPressed: widget.onOpenStats,
                    style: TextButton.styleFrom(
                      foregroundColor: k.accent,
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text(
                      'Statistiques',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                if (sortedDays.isEmpty)
                  KauriCard(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      children: [
                        Icon(Icons.receipt_long_outlined, size: 36, color: k.muted),
                        const SizedBox(height: 10),
                        Text(
                          hasFilters
                              ? 'Aucune dépense ne correspond à votre recherche.'
                              : 'Aucune dépense enregistrée pour le moment.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: k.muted, fontSize: 13),
                        ),
                        const SizedBox(height: 14),
                        if (!hasFilters)
                          FilledButton.icon(
                            onPressed: widget.onAddExpense,
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: const Text('Ajouter une dépense'),
                          ),
                      ],
                    ),
                  )
                else
                  for (final day in sortedDays) ...[
                    Padding(
                      padding: const EdgeInsets.only(top: 10, bottom: 8, left: 2, right: 2),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            KauriFormat.daySectionLabel(day, now),
                            style: TextStyle(
                              color: k.muted,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '-${KauriFormat.formatAmount(grouped[day]!.fold(0, (s, e) => s + e.amountXof), store.currency, compact: store.currency == CurrencyCode.xof)}',
                            style: TextStyle(
                              color: k.muted,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                    ),
                    for (final expense in grouped[day]!) ...[
                      ExpenseRowCard(
                        expense: expense,
                        currency: store.currency,
                        onTap: () => widget.onEditExpense(expense),
                        onDelete: () => _confirmDelete(context, expense),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
