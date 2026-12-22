import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/expense.dart';
import '../state/kauri_store.dart';
import '../theme/kauri_theme.dart';

class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({
    super.key,
    required this.store,
    this.existing,
  });

  final KauriStore store;
  final Expense? existing;

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  late String _amountStr;
  late ExpenseCategory _category;
  late PaymentMethod _payment;
  late DateTime _selectedDate;
  late final TextEditingController _noteCtrl;

  bool get _isEditing => widget.existing != null;
  CurrencyCode get _currency => widget.store.currency;

  @override
  void initState() {
    super.initState();
    final ex = widget.existing;
    if (ex != null) {
      if (_currency == CurrencyCode.xof) {
        _amountStr = ex.amountXof.toString();
      } else {
        final eur = ex.amountXof / kXofPerEur;
        _amountStr = eur.toStringAsFixed(2);
      }
      _category = ex.category;
      _payment = ex.payment;
      _selectedDate = ex.timestamp;
      _noteCtrl = TextEditingController(text: ex.label);
    } else {
      _amountStr = '0';
      _category = ExpenseCategory.food;
      _payment = PaymentMethod.momo;
      _selectedDate = widget.store.now;
      _noteCtrl = TextEditingController();
    }
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  int _parseAmountXof() {
    final normalized = _amountStr.replaceAll(',', '.');
    final value = double.tryParse(normalized) ?? 0;
    if (_currency == CurrencyCode.xof) return value.round();
    return (value * kXofPerEur).round();
  }

  String _displayAmount() {
    if (_currency == CurrencyCode.xof) {
      final clean = _amountStr.replaceAll(RegExp(r'[^\d]'), '');
      final trimmed = clean.isEmpty ? '0' : clean.replaceFirst(RegExp(r'^0+(?=\d)'), '');
      return trimmed.replaceAllMapped(
        RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
        (m) => '${m[1]}\u202F',
      );
    }
    return _amountStr.replaceAll('.', ',');
  }

  void _pressKey(String key) {
    HapticFeedback.selectionClick();
    setState(() {
      if (key == 'C') {
        _amountStr = '0';
        return;
      }
      if (key == '⌫') {
        _amountStr =
            _amountStr.length > 1 ? _amountStr.substring(0, _amountStr.length - 1) : '0';
        return;
      }
      if (key == '.') {
        if (_currency == CurrencyCode.eur && !_amountStr.contains('.')) {
          _amountStr = '$_amountStr.';
        }
        return;
      }
      if (_amountStr == '0') {
        _amountStr = key;
      } else if (_amountStr.length < 9) {
        if (_amountStr.contains('.') &&
            _amountStr.split('.').last.length >= 2) {
          return;
        }
        _amountStr += key;
      }
    });
  }

  void _quickAdd(num delta) {
    HapticFeedback.lightImpact();
    setState(() {
      final cur = double.tryParse(_amountStr.replaceAll(',', '.')) ?? 0;
      final next = cur + delta;
      _amountStr = _currency == CurrencyCode.xof
          ? next.round().toString()
          : next.toStringAsFixed(next % 1 == 0 ? 0 : 2);
    });
  }

  Future<void> _pickDate() async {
    final now = widget.store.now;
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 1),
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedDate = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _selectedDate.hour,
          _selectedDate.minute,
        );
      });
    }
  }

  Future<void> _save() async {
    final amountXof = _parseAmountXof();
    if (amountXof <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saisissez un montant supérieur à 0')),
      );
      return;
    }

    HapticFeedback.mediumImpact();
    if (_isEditing) {
      await widget.store.updateExpense(
        widget.existing!.copyWith(
          label: _noteCtrl.text.trim().isEmpty
              ? _category.label
              : _noteCtrl.text.trim(),
          category: _category,
          amountXof: amountXof,
          payment: _payment,
          timestamp: _selectedDate,
        ),
      );
    } else {
      await widget.store.addExpense(
        label: _noteCtrl.text,
        category: _category,
        amountXof: amountXof,
        payment: _payment,
        timestamp: _selectedDate,
      );
    }

    if (mounted) Navigator.of(context).pop(true);
  }

  Future<void> _deleteExisting() async {
    final ex = widget.existing;
    if (ex == null) return;
    await widget.store.deleteExpense(ex.id);
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final k = context.kauri;
    final quickSteps = _currency == CurrencyCode.xof
        ? const [500, 1000, 2500, 5000]
        : const [2, 5, 10, 20];
    final keypadKeys = _currency == CurrencyCode.xof
        ? const ['1', '2', '3', '4', '5', '6', '7', '8', '9', 'C', '0', '⌫']
        : const ['1', '2', '3', '4', '5', '6', '7', '8', '9', '.', '0', '⌫'];
    final dateLabel = KauriFormat.daySectionLabel(_selectedDate, widget.store.now);

    return Scaffold(
      backgroundColor: k.bg,
      appBar: AppBar(
        title: Text(_isEditing ? 'Modifier la dépense' : 'Nouvelle dépense'),
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close_rounded),
        ),
        actions: [
          if (_isEditing)
            IconButton(
              tooltip: 'Supprimer',
              onPressed: _deleteExisting,
              icon: Icon(Icons.delete_outline_rounded, color: k.danger),
            ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Column(
                  children: [
                    const SizedBox(height: 6),
                    // Amount readout
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              _displayAmount(),
                              style: TextStyle(
                                color: k.text,
                                fontSize: 44,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -1.0,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _currency.symbol,
                          style: TextStyle(
                            color: k.accent,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Quick amount chips
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      alignment: WrapAlignment.center,
                      children: [
                        for (final step in quickSteps)
                          ActionChip(
                            onPressed: () => _quickAdd(step),
                            backgroundColor: k.accentSoft,
                            side: BorderSide.none,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999),
                            ),
                            label: Text(
                              '+${step.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]} ')}',
                              style: TextStyle(
                                color: k.accent,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Categories 3x2 grid
                    GridView.builder(
                      itemCount: ExpenseCategory.values.length,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                        mainAxisExtent: 64,
                      ),
                      itemBuilder: (_, idx) {
                        final c = ExpenseCategory.values[idx];
                        return _CategoryTile(
                          category: c,
                          selected: _category == c,
                          onTap: () => setState(() => _category = c),
                        );
                      },
                    ),

                    const SizedBox(height: 12),

                    // Note input
                    TextField(
                      controller: _noteCtrl,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: 'Libellé (ex. Déjeuner, zémidjan...)',
                        prefixIcon: Icon(Icons.edit_note_rounded, color: k.muted),
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Payment method & date row
                    Row(
                      children: [
                        for (final p in PaymentMethod.values)
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: p == PaymentMethod.card ? 0 : 6,
                              ),
                              child: GestureDetector(
                                onTap: () => setState(() => _payment = p),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  decoration: BoxDecoration(
                                    color: _payment == p ? k.accent : k.surface,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: _payment == p ? k.accent : k.border,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    p.label,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: _payment == p ? k.accentText : k.muted,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: _pickDate,
                        icon: Icon(Icons.calendar_today_outlined, size: 16, color: k.accent),
                        label: Text(
                          'Date : $dateLabel',
                          style: TextStyle(
                            color: k.text,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Keypad + Save CTA pinned cleanly to bottom
            Container(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
              decoration: BoxDecoration(
                color: k.bg,
                border: Border(top: BorderSide(color: k.border)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GridView.builder(
                    itemCount: keypadKeys.length,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      mainAxisExtent: 46,
                    ),
                    itemBuilder: (_, idx) {
                      final key = keypadKeys[idx];
                      final isClear = key == 'C';
                      return Material(
                        color: k.surface,
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => _pressKey(key),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: k.border),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              key,
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w700,
                                color: isClear ? k.danger : k.text,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton(
                      onPressed: _save,
                      style: FilledButton.styleFrom(
                        backgroundColor: k.accent,
                        foregroundColor: k.accentText,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: Text(
                        _isEditing
                            ? 'Enregistrer les modifications'
                            : 'Enregistrer la dépense',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final ExpenseCategory category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final k = context.kauri;
    final bg = selected
        ? category.chipBackground(context.isDarkMode)
        : k.surface;
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? category.color : k.border,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                category.icon,
                size: 20,
                color: selected ? category.color : k.muted,
              ),
              const SizedBox(height: 4),
              Text(
                category.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? category.color : k.text,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
