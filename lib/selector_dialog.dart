import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

import 'card_view.dart';
import 'theme/app_theme.dart';

/// Base dialog used for selection prompts.
class SelectorDialog extends StatelessWidget {
  final String title;
  final List<Widget> content;

  SelectorDialog({required this.title, required this.content});

  @override
  Widget build(BuildContext context) => AlertDialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
        contentPadding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400, minWidth: 260),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionLabel(title.tr()),
              const SizedBox(height: 12),
              ...content,
            ],
          ),
        ),
      );
}

/// A tappable option row used inside selector dialogs.
class SelectorOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const SelectorOption({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Material(
        color: selected ? p.accent.withValues(alpha: 0.10) : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: selected ? p.accent.withValues(alpha: 0.14) : p.surfaceAlt,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(icon, size: 20, color: selected ? p.accent : p.muted),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontSize: 14,
                          color: selected ? p.accent : p.ink,
                          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                        ),
                  ),
                ),
                if (selected) Icon(Icons.check_circle, size: 20, color: p.accent),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
