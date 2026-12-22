import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/expense.dart';
import '../state/kauri_store.dart';
import '../theme/kauri_theme.dart';
import '../widgets/common_widgets.dart';

class BudgetsScreen extends StatefulWidget {
  const BudgetsScreen({super.key, required this.store});

  final KauriStore store;

  @override
  State<BudgetsScreen> createState() => _BudgetsScreenState();
}

class _BudgetsScreenState extends State<BudgetsScreen> {
  ExpenseCategory? _expandedCat;

  Future<void> _editName() async {
    final ctrl = TextEditingController(text: widget.store.userName);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Votre prénom'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'Ex. Koffi, Amina...'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(ctrl.text),
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (result != null && result.trim().isNotEmpty) {
      await widget.store.setUserName(result);
    }
  }

  Future<void> _exportCsv() async {
    final csv = widget.store.toCsv();
    await Clipboard.setData(ClipboardData(text: csv));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Export CSV copié (${widget.store.expenses.length} dépenses)',
        ),
      ),
    );
  }

  Future<void> _confirmResetData() async {
    final action = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Gérer les données'),
        content: const Text(
          'Souhaitez-vous restaurer les données de démonstration ou tout effacer ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop('clear'),
            style: TextButton.styleFrom(foregroundColor: context.kauri.danger),
            child: const Text('Tout effacer'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop('seed'),
            child: const Text('Restaurer démo'),
          ),
        ],
      ),
    );
    if (action == 'clear') {
      await widget.store.clearAllExpenses();
    } else if (action == 'seed') {
      await widget.store.restoreSeedData();
    }
  }

  Future<void> _pickReminderHour() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: widget.store.reminderHour, minute: 0),
    );
    if (picked != null) {
      await widget.store.setReminderHour(picked.hour);
    }
  }

  @override
  Widget build(BuildContext context) {
    final k = context.kauri;
    final store = widget.store;
    final monthSpend = store.monthTotalXof;
    final monthBudget = store.totalMonthlyBudgetXof;
    final monthRatio = monthBudget > 0 ? monthSpend / monthBudget : 1.0;
    final projected = store.projectedMonthXof;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 100),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Budgets & Objectifs',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: k.text,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                KauriFormat.monthFull(store.now),
                style: TextStyle(
                  color: k.muted,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // Monthly global budget card
          KauriCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Budget mensuel global',
                      style: TextStyle(color: k.muted, fontSize: 13),
                    ),
                    StatusPill(
                      label: '${(monthRatio * 100).round()}%',
                      foreground: k.statusColor(monthRatio),
                      background: k.statusSoftColor(monthRatio),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Flexible(
                      child: Text(
                        KauriFormat.formatAmount(monthSpend, store.currency),
                        style: TextStyle(
                          color: k.text,
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '/ ${KauriFormat.formatAmount(monthBudget, store.currency, compact: store.currency == CurrencyCode.xof)}',
                      style: TextStyle(
                        color: k.muted,
                        fontSize: 13,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                BudgetProgressBar(
                  ratio: monthRatio,
                  color: k.statusColor(monthRatio),
                  height: 10,
                ),
                const SizedBox(height: 12),
                Text(
                  'Projection fin de mois : ${KauriFormat.formatAmount(projected, store.currency)}',
                  style: TextStyle(
                    color: projected > monthBudget ? k.warn : k.muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Plafond journalier',
                      style: TextStyle(
                        color: k.text,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Row(
                      children: [
                        _StepButton(
                          icon: Icons.remove_rounded,
                          onTap: () => store.setDailyBudget(store.dailyBudgetXof - 1000),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Text(
                            KauriFormat.formatAmount(
                              store.dailyBudgetXof,
                              store.currency,
                              compact: store.currency == CurrencyCode.xof,
                            ),
                            style: TextStyle(
                              color: k.text,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                        _StepButton(
                          icon: Icons.add_rounded,
                          onTap: () => store.setDailyBudget(store.dailyBudgetXof + 1000),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          SectionHeader(
            title: 'Plafonds par catégorie',
            trailing: Text(
              'Toucher pour ajuster',
              style: TextStyle(color: k.muted, fontSize: 12),
            ),
          ),
          const SizedBox(height: 10),

          for (final cat in ExpenseCategory.values) ...[
            Builder(builder: (_) {
              final spend = store.monthSpendForCategory(cat);
              final limit = store.budgetForCategory(cat);
              final ratio = limit > 0 ? spend / limit : 1.0;
              final expanded = _expandedCat == cat;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: KauriCard(
                  borderRadius: 16,
                  padding: const EdgeInsets.all(13),
                  onTap: () => setState(() => _expandedCat = expanded ? null : cat),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          CategoryIconBadge(category: cat, size: 38, iconSize: 18),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      cat.label,
                                      style: TextStyle(
                                        color: k.text,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      '${KauriFormat.formatAmount(spend, store.currency, compact: store.currency == CurrencyCode.xof)} / ${KauriFormat.formatAmount(limit, store.currency, compact: store.currency == CurrencyCode.xof)}',
                                      style: TextStyle(
                                        color: ratio > 0.9 ? k.statusColor(ratio) : k.muted,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        fontFeatures: const [FontFeature.tabularFigures()],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 7),
                                BudgetProgressBar(
                                  ratio: ratio,
                                  color: k.statusColor(ratio),
                                  height: 7,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (expanded) ...[
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: Slider(
                                value: limit.toDouble().clamp(5000, 250000),
                                min: 5000,
                                max: 250000,
                                divisions: 49,
                                onChanged: (val) =>
                                    store.setCategoryBudget(cat, val.round()),
                              ),
                            ),
                            SizedBox(
                              width: 78,
                              child: Text(
                                KauriFormat.formatAmount(
                                  limit,
                                  store.currency,
                                  compact: store.currency == CurrencyCode.xof,
                                ),
                                textAlign: TextAlign.right,
                                style: TextStyle(
                                  color: k.text,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  fontFeatures: const [FontFeature.tabularFigures()],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
          ],

          const SizedBox(height: 16),
          const SectionHeader(title: 'Alertes & Préférences'),
          const SizedBox(height: 10),

          KauriCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Rappel du soir (${store.reminderHour}h00)',
                    style: TextStyle(
                      color: k.text,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    'Noter les dépenses de la journée',
                    style: TextStyle(color: k.muted, fontSize: 12),
                  ),
                  value: store.reminderEvening,
                  onChanged: (v) => store.setReminderEvening(v),
                ),
                if (store.reminderEvening)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: _pickReminderHour,
                      icon: const Icon(Icons.schedule_rounded, size: 16),
                      label: const Text('Changer l’heure du rappel'),
                    ),
                  ),
                Divider(color: k.border, height: 1),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Alerte à 80 % du plafond',
                    style: TextStyle(
                      color: k.text,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    'Prévenir avant dépassement de budget',
                    style: TextStyle(color: k.muted, fontSize: 12),
                  ),
                  value: store.alert80Percent,
                  onChanged: (v) => store.setAlert80Percent(v),
                ),
                Divider(color: k.border, height: 1),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.currency_exchange_rounded, color: k.accent),
                  title: Text(
                    'Devise',
                    style: TextStyle(color: k.text, fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  trailing: SegmentedButton<CurrencyCode>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(value: CurrencyCode.xof, label: Text('FCFA')),
                      ButtonSegment(value: CurrencyCode.eur, label: Text('EUR')),
                    ],
                    selected: {store.currency},
                    onSelectionChanged: (s) => store.setCurrency(s.first),
                  ),
                ),
                Divider(color: k.border, height: 1),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.brightness_6_outlined, color: k.accent),
                  title: Text(
                    'Thème',
                    style: TextStyle(color: k.text, fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  trailing: SegmentedButton<ThemeMode>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(value: ThemeMode.light, icon: Icon(Icons.light_mode_outlined, size: 16)),
                      ButtonSegment(value: ThemeMode.dark, icon: Icon(Icons.dark_mode_outlined, size: 16)),
                      ButtonSegment(value: ThemeMode.system, icon: Icon(Icons.phone_android_rounded, size: 16)),
                    ],
                    selected: {store.themeMode},
                    onSelectionChanged: (s) => store.setThemeMode(s.first),
                  ),
                ),
                Divider(color: k.border, height: 1),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.person_outline_rounded, color: k.accent),
                  title: Text(
                    'Prénom affiché',
                    style: TextStyle(color: k.text, fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  trailing: Text(
                    store.userName,
                    style: TextStyle(color: k.muted, fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  onTap: _editName,
                ),
                Divider(color: k.border, height: 1),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.download_outlined, color: k.accent),
                  title: Text(
                    'Exporter en CSV',
                    style: TextStyle(color: k.text, fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    'Copier toutes les dépenses dans le presse-papiers',
                    style: TextStyle(color: k.muted, fontSize: 12),
                  ),
                  onTap: _exportCsv,
                ),
                Divider(color: k.border, height: 1),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.restart_alt_rounded, color: k.warn),
                  title: Text(
                    'Réinitialiser ou effacer les données',
                    style: TextStyle(color: k.text, fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  onTap: _confirmResetData,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final k = context.kauri;
    return Material(
      color: k.surfaceAlt,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: SizedBox(
          width: 32,
          height: 32,
          child: Icon(icon, size: 18, color: k.text),
        ),
      ),
    );
  }
}
