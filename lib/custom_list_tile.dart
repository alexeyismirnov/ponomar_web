import 'package:flutter/material.dart';

import 'theme/app_theme.dart';

/// Editorial list row: optional leading widget, title/subtitle, trailing chevron.
class CustomListTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final double padding;
  final bool reversed;
  final String? lang;
  final Widget? leading;

  CustomListTile({
    super.key,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.lang,
    this.padding = 5,
    this.reversed = false,
    this.leading,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final hasSubtitle = (subtitle?.length ?? 0) > 0;

    final titleWidget = Text(title,
        textAlign: TextAlign.left,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: p.ink,
              height: 1.3,
            ));
    final subtitleWidget = Text(subtitle ?? '',
        textAlign: TextAlign.left,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: p.muted, height: 1.35));

    final texts = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: reversed
          ? [
              if (hasSubtitle) ...[subtitleWidget, const SizedBox(height: 1)],
              titleWidget,
            ]
          : [titleWidget, if (hasSubtitle) ...[const SizedBox(height: 1), subtitleWidget]],
    );

    // Disable text selection so drag/click is treated as a tap (opens the item)
    // instead of selecting the title — important on Flutter web.
    return SelectionContainer.disabled(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: padding + 5, horizontal: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (leading != null) ...[leading!, const SizedBox(width: 12)],
                Expanded(child: texts),
                const SizedBox(width: 8),
                Icon(Icons.chevron_right_rounded, size: 20, color: p.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
