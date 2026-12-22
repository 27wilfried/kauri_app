import 'package:material_ui/material_ui.dart';

import '../models/expense.dart';
import '../state/kauri_store.dart';
import '../theme/kauri_theme.dart';
import '../widgets/charts.dart';
import '../widgets/common_widgets.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key, required this.store});

  final KauriStore store;

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  bool _isWeek = true;
  int _selectedBar = 6;

  @override
  Widget build(BuildContext context) {
    final k = context.kauri;
    final store = widget.store;

    final series = _isWeek ? store.last7DaysSeries() : store.last4WeeksSeries();
    final safeIdx = _selectedBar.clamp(0, series.length - 1);
    final activePoint = series[safeIdx];
    final totalXof = _isWeek ? store.weekTotalXof : store.monthTotalXof;
    final delta = _isWeek ? store.weekDeltaPercent : 0;

    final catMap = store.categoryTotals(isWeek: _isWeek);
    final sortedCats = ExpenseCategory.values.toList()
      ..sort((a, b) => (catMap[b] ?? 0).compareTo(catMap[a] ?? 0));
    final catSum = catMap.values.fold(0, (s, v) => s + v);

    final payMap = store.paymentTotals(isWeek: _isWeek);
    final paySum = payMap.values.fold(0, (s, v) => s + v);

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 100),
        children: [
          // Header + segmented control
          Row(
            children: [
              Expanded(
                child: Text(
                  'Statistiques',
                  style: TextStyle(
                    color: k.text,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: k.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: k.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _PeriodTab(
                      label: 'Semaine',
                      active: _isWeek,
                      onTap: () => setState(() {
                        _isWeek = true;
                        _selectedBar = 6;
                      }),
                    ),
                    _PeriodTab(
                      label: 'Mois',
                      active: !_isWeek,
                      onTap: () => setState(() {
                        _isWeek = false;
                        _selectedBar = 3;
                      }),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // Summary card
          KauriCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _isWeek
                          ? 'Total des 7 derniers jours'
                          : 'Total de ${KauriFormat.monthFull(store.now)}',
                      style: TextStyle(color: k.muted, fontSize: 13),
                    ),
                    if (_isWeek && delta != 0)
                      StatusPill(
                        label: '${delta > 0 ? '+' : ''}$delta%',
                        foreground: delta <= 0 ? k.accent : k.warn,
                        background: delta <= 0 ? k.accentSoft : k.warnSoft,
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  KauriFormat.formatAmount(totalXof, store.currency),
                  style: TextStyle(
                    color: k.text,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${activePoint.fullLabel} : ${KauriFormat.formatAmount(activePoint.amountXof, store.currency)} (${activePoint.count} op.)',
                  style: TextStyle(
                    color: k.muted,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Interactive bar chart card
          KauriCard(
            padding: const EdgeInsets.fromLTRB(14, 18, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _isWeek ? 'Dépenses par jour' : 'Dépenses par semaine',
                      style: TextStyle(
                        color: k.text,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (_isWeek)
                      Text(
                        'Objectif : ${KauriFormat.formatAmount(store.dailyBudgetXof, store.currency, compact: store.currency == CurrencyCode.xof)}',
                        style: TextStyle(
                          color: k.muted,
                          fontSize: 12,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                InteractiveBarChart(
                  points: series,
                  selectedIndex: safeIdx,
                  dailyTargetXof: _isWeek ? store.dailyBudgetXof : null,
                  onSelect: (idx) => setState(() => _selectedBar = idx),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Donut & category breakdown
          KauriCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Répartition par catégorie',
                  style: TextStyle(
                    color: k.text,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    CategoryDonutChart(
                      segments: [
                        for (final c in sortedCats)
                          DonutSegment(
                            label: c.label,
                            value: catMap[c] ?? 0,
                            color: c.color,
                          ),
                      ],
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        children: [
                          for (final c in sortedCats) ...[
                            _CategoryBreakdownRow(
                              category: c,
                              amountXof: catMap[c] ?? 0,
                              totalXof: catSum,
                              currency: store.currency,
                            ),
                            if (c != sortedCats.last) const SizedBox(height: 10),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Payment method distribution
          KauriCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Par moyen de paiement',
                  style: TextStyle(
                    color: k.text,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    for (final p in PaymentMethod.values)
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: p == PaymentMethod.card ? 0 : 8,
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: k.surfaceAlt,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(p.icon, size: 18, color: k.accent),
                                const SizedBox(height: 6),
                                Text(
                                  p.label,
                                  style: TextStyle(color: k.muted, fontSize: 12),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  paySum > 0
                                      ? '${(((payMap[p] ?? 0) / paySum) * 100).round()}%'
                                      : '0%',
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
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PeriodTab extends StatelessWidget {
  const _PeriodTab({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final k = context.kauri;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: active ? k.accent : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: active ? k.accentText : k.muted,
          ),
        ),
      ),
    );
  }
}

class _CategoryBreakdownRow extends StatelessWidget {
  const _CategoryBreakdownRow({
    required this.category,
    required this.amountXof,
    required this.totalXof,
    required this.currency,
  });

  final ExpenseCategory category;
  final int amountXof;
  final int totalXof;
  final CurrencyCode currency;

  @override
  Widget build(BuildContext context) {
    final k = context.kauri;
    final ratio = totalXof > 0 ? amountXof / totalXof : 0.0;
    final pct = (ratio * 100).round();

    return Column(
      children: [
        Row(
          children: [
            Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(
                color: category.color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                category.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: k.text,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Text(
              '$pct%',
              style: TextStyle(
                color: k.text,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        BudgetProgressBar(ratio: ratio, color: category.color, height: 6),
      ],
    );
  }
}
