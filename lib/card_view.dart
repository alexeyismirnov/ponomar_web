import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

import 'theme/app_theme.dart';

/// Small-caps section label with a short gold rule — the editorial
/// section marker used across the app.
class SectionLabel extends StatelessWidget {
  final String text;
  final Widget? trailing;

  const SectionLabel(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      children: [
        Container(
          width: 22,
          height: 2,
          decoration: BoxDecoration(
            color: p.gold,
            borderRadius: BorderRadius.circular(1),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: p.muted,
                  letterSpacing: 1.6,
                ),
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

/// The standard content card used across the app.
class CardWithTitle extends StatelessWidget {
  final String title;
  final Widget content;
  final Widget? trailing;

  const CardWithTitle({Key? key, required this.title, required this.content, this.trailing})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.border),
        boxShadow: [
          BoxShadow(color: p.shadow, blurRadius: 18, offset: const Offset(0, 6)),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title.isNotEmpty) ...[
            SectionLabel(title.tr(), trailing: trailing),
            const SizedBox(height: 12),
          ],
          content,
        ],
      ),
    );
  }
}

/// Plain surface card without a section label.
class SectionCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const SectionCard({Key? key, required this.child, this.padding = const EdgeInsets.all(18)})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.border),
        boxShadow: [
          BoxShadow(color: p.shadow, blurRadius: 18, offset: const Offset(0, 6)),
        ],
      ),
      padding: padding,
      child: child,
    );
  }
}
