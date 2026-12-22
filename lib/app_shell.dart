import 'package:material_ui/material_ui.dart';

import '../models/expense.dart';
import '../screens/add_expense_screen.dart';
import '../screens/budgets_screen.dart';
import '../screens/home_screen.dart';
import '../screens/stats_screen.dart';
import '../state/kauri_store.dart';
import '../theme/kauri_theme.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.store});

  final KauriStore store;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _tabIndex = 0;

  Future<void> _openAddModal({Expense? existing}) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => AddExpenseScreen(
          store: widget.store,
          existing: existing,
        ),
      ),
    );
    if (saved == true && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              existing == null ? 'Dépense enregistrée' : 'Dépense mise à jour',
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final k = context.kauri;
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: k.bg,
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: IndexedStack(
                index: _tabIndex,
                children: [
                  HomeScreen(
                    store: widget.store,
                    onAddExpense: () => _openAddModal(),
                    onEditExpense: (e) => _openAddModal(existing: e),
                    onOpenStats: () => setState(() => _tabIndex = 1),
                    onOpenBudgets: () => setState(() => _tabIndex = 2),
                  ),
                  StatsScreen(store: widget.store),
                  BudgetsScreen(store: widget.store),
                ],
              ),
            ),
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: k.surface,
              border: Border(top: BorderSide(color: k.border)),
            ),
            child: SafeArea(
              top: false,
              child: SizedBox(
                height: 68,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _NavItem(
                      icon: Icons.home_rounded,
                      label: 'Accueil',
                      selected: _tabIndex == 0,
                      onTap: () => setState(() => _tabIndex = 0),
                    ),
                    _NavItem(
                      icon: Icons.bar_chart_rounded,
                      label: 'Stats',
                      selected: _tabIndex == 1,
                      onTap: () => setState(() => _tabIndex = 1),
                    ),
                    // Centered quick-add FAB
                    GestureDetector(
                      onTap: () => _openAddModal(),
                      child: Container(
                        key: const ValueKey('fab-add-expense'),
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: k.accent,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: k.accent.withValues(alpha: 0.32),
                              blurRadius: 14,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.add_rounded,
                          color: k.accentText,
                          size: 28,
                        ),
                      ),
                    ),
                    _NavItem(
                      icon: Icons.pie_chart_outline_rounded,
                      label: 'Budgets',
                      selected: _tabIndex == 2,
                      onTap: () => setState(() => _tabIndex = 2),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final k = context.kauri;
    final color = selected ? k.accent : k.muted;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
