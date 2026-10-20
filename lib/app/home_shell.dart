import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:shwe_tin/core/common/cubits/theme_cubit.dart';
import 'package:shwe_tin/core/common/widgets/language_toggle_button.dart';
import 'package:shwe_tin/core/localization/app_strings.dart';
import 'package:shwe_tin/core/theme/app_pallete.dart';
import 'package:shwe_tin/features/designs/presentation/pages/designs_page.dart';
import 'package:shwe_tin/features/designs/presentation/pages/saved_designs_page.dart';
import 'package:shwe_tin/features/prices/domain/entities/gold_calculator_input.dart';
import 'package:shwe_tin/features/prices/presentation/pages/gold_calculator_screen.dart';
import 'package:shwe_tin/features/prices/presentation/pages/prices_page.dart';
import 'package:shwe_tin/features/shops/presentation/pages/shops_page.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const int _calculatorTab = 2;

  int _index = 0;
  GoldCalculatorInput? _calculatorPrefill;
  int _calculatorRevision = 0;

  void _selectTab(int index) {
    if (_index == index) return;
    setState(() => _index = index);
  }

  void _openCalculator(GoldCalculatorInput? input) {
    setState(() {
      _index = _calculatorTab;
      if (input != null) {
        _calculatorPrefill = input;
        _calculatorRevision++;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final theme = Theme.of(context);
    final tr = context.tr;
    final titles = [
      tr.titlePrices,
      tr.titleDesigns,
      tr.titleCalculator,
      tr.titleShops,
      tr.titleSaved,
    ];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 34,
              width: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppPallete.gold.withValues(alpha: 0.4),
                ),
                color: AppPallete.gold.withValues(alpha: 0.08),
              ),
              child: const Icon(
                Icons.diamond_outlined,
                color: AppPallete.gold,
                size: 18,
              ),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'SHWE TIN',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2.6,
                    ),
                  ),
                  Text(
                    titles[_index],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.textTheme.bodySmall?.color?.withValues(
                        alpha: 0.55,
                      ),
                      letterSpacing: 0.2,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          const LanguageToggleButton(),
          IconButton(
            tooltip: isDark ? tr.switchToLightMode : tr.switchToDarkMode,
            onPressed: () => context.read<ThemeCubit>().toggle(),
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              color: AppPallete.gold,
            ),
          ),
          const SizedBox(width: 6),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: AppPallete.gold.withValues(alpha: 0.16),
          ),
        ),
      ),
      body: IndexedStack(
        index: _index,
        children: [
          PricesPage(
            onOpenCalculator: _openCalculator,
            onOpenDesigns: () => _selectTab(1),
          ),
          DesignsPage(onOpenCalculator: _openCalculator),
          GoldCalculatorScreen(
            prefill: _calculatorPrefill,
            prefillRevision: _calculatorRevision,
          ),
          const ShopsPage(),
          SavedDesignsPage(
            onBrowse: () => _selectTab(1),
            onOpenCalculator: _openCalculator,
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: _CalculatorFab(
        active: _index == _calculatorTab,
        tooltip: tr.goldCalculatorTooltip,
        onPressed: () => _openCalculator(null),
      ),
      bottomNavigationBar: _ShellBottomBar(
        index: _index,
        onSelect: _selectTab,
        labels: [tr.tabPrices, tr.tabDesigns, tr.tabShops, tr.tabSaved],
      ),
    );
  }
}

/// Metallic-gold circular shortcut into the dedicated calculator tab.
class _CalculatorFab extends StatelessWidget {
  const _CalculatorFab({
    required this.active,
    required this.tooltip,
    required this.onPressed,
  });

  final bool active;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppPallete.gold.withValues(alpha: active ? 0.45 : 0.18),
            blurRadius: active ? 22 : 12,
            spreadRadius: active ? 3 : 1,
          ),
        ],
      ),
      child: FloatingActionButton(
        heroTag: 'gold_calculator_fab',
        tooltip: tooltip,
        onPressed: onPressed,
        shape: const CircleBorder(),
        backgroundColor: AppPallete.gold,
        foregroundColor: AppPallete.onyx,
        elevation: active ? 8 : 3,
        child: const Icon(Icons.calculate_outlined, size: 26),
      ),
    );
  }
}

class _ShellBottomBar extends StatelessWidget {
  const _ShellBottomBar({
    required this.index,
    required this.onSelect,
    required this.labels,
  });

  final int index;
  final ValueChanged<int> onSelect;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BottomAppBar(
      color: theme.colorScheme.surface,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.black.withValues(alpha: 0.35),
      elevation: 12,
      shape: const CircularNotchedRectangle(),
      notchMargin: 8,
      padding: EdgeInsets.zero,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              _NavItem(
                icon: Icons.trending_up_outlined,
                selectedIcon: Icons.trending_up_rounded,
                label: labels[0],
                selected: index == 0,
                onTap: () => onSelect(0),
              ),
              _NavItem(
                icon: Icons.diamond_outlined,
                selectedIcon: Icons.diamond_rounded,
                label: labels[1],
                selected: index == 1,
                onTap: () => onSelect(1),
              ),
              const SizedBox(width: 48),
              _NavItem(
                icon: Icons.storefront_outlined,
                selectedIcon: Icons.storefront_rounded,
                label: labels[2],
                selected: index == 3,
                onTap: () => onSelect(3),
              ),
              _NavItem(
                icon: Icons.bookmark_border_rounded,
                selectedIcon: Icons.bookmark_rounded,
                label: labels[3],
                selected: index == 4,
                onTap: () => onSelect(4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final color = selected
        ? AppPallete.gold
        : Theme.of(
            context,
          ).colorScheme.onSurfaceVariant.withValues(alpha: 0.85);

    return Expanded(
      child: InkResponse(
        onTap: onTap,
        radius: 34,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(selected ? selectedIcon : icon, size: 21, color: color),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.labelSmall?.copyWith(
                color: color,
                fontSize: 10.5,
                height: 1.4,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
