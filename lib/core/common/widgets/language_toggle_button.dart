import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:shwe_tin/core/localization/app_language.dart';
import 'package:shwe_tin/core/localization/language_cubit.dart';
import 'package:shwe_tin/core/theme/app_pallete.dart';

/// Compact Luxury Gold & Onyx segmented `EN | မြန်မာ` switch.
///
/// The active segment is an [AnimatedContainer] so the gold indicator glides
/// between the two labels. Placed in the AppBar actions of every main tab.
class LanguageToggleButton extends StatelessWidget {
  const LanguageToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    final language = context.watch<LanguageCubit>().state;
    final scheme = Theme.of(context).colorScheme;

    return Tooltip(
      message: 'English / မြန်မာ',
      child: Container(
        height: 34,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          color: scheme.surfaceContainerHighest.withValues(alpha: 0.55),
          border: Border.all(color: scheme.outline.withValues(alpha: 0.8)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _LanguageSegment(
              key: const Key('language_toggle_en'),
              label: 'EN',
              selected: language == AppLanguage.en,
              onTap: () =>
                  context.read<LanguageCubit>().setLanguage(AppLanguage.en),
            ),
            _LanguageSegment(
              key: const Key('language_toggle_my'),
              label: 'မြန်မာ',
              selected: language == AppLanguage.my,
              onTap: () =>
                  context.read<LanguageCubit>().setLanguage(AppLanguage.my),
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageSegment extends StatelessWidget {
  const _LanguageSegment({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      selected: selected,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            color: selected ? AppPallete.gold : Colors.transparent,
          ),
          child: Text(
            label,
            maxLines: 1,
            style: textTheme.labelSmall?.copyWith(
              fontSize: 10.5,
              height: 1.45,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.4,
              color: selected
                  ? AppPallete.onyx
                  : Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.72),
            ),
          ),
        ),
      ),
    );
  }
}
