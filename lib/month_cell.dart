import 'package:flutter/material.dart';
import 'package:auto_size_text/auto_size_text.dart';

import 'church_fasting.dart';
import 'church_calendar.dart';
import 'month_config.dart';
import 'extensions.dart';
import 'theme/app_theme.dart';

class MonthViewCell extends StatelessWidget {
  final DateTime date;
  const MonthViewCell(this.date);

  @override
  Widget build(BuildContext context) {
    var config = MonthViewConfig.of(context)!;
    final p = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final now = DateTime.now();
    final today = DateTime.utc(now.year, now.month, now.day);

    return FutureBuilder<FastingModel>(
        future: ChurchFasting.forDate(date, context.languageCode),
        builder: (BuildContext context, AsyncSnapshot<FastingModel> snapshot) {
          final fasting = snapshot.data;

          final isGreatFeast = Cal.getGreatFeast(date).isNotEmpty;
          final isSunday = date.weekday == DateTime.sunday;
          final isToday = date == today && config.highlightToday;

          final isFasting = fasting != null &&
              fasting.type != FastingType.noFast &&
              fasting.type != FastingType.noFastMonastic;

          final Color? tint = (fasting != null && isFasting)
              ? fasting.type.color.withValues(alpha: isDark ? 0.32 : 0.20)
              : null;

          Color textColor = p.ink;
          if (isGreatFeast || isSunday) textColor = p.feast;

          final dayText = AutoSizeText(
            "${date.day}",
            maxLines: 1,
            minFontSize: 8,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: displayFont,
              fontWeight: (isGreatFeast || isSunday) ? FontWeight.w700 : FontWeight.w600,
              fontSize: 18,
              color: isToday ? p.onAccent : textColor,
            ),
          );

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.pop(context, date),
            // Footprint is exactly cellWidth x cellHeight so the Wrap grid stays aligned.
            child: SizedBox(
              width: config.cellWidth,
              height: config.cellHeight,
              child: Padding(
                padding: const EdgeInsets.all(2),
                child: Container(
                  decoration: BoxDecoration(
                    color: isToday ? p.accent : tint,
                    borderRadius: BorderRadius.circular(12),
                    border: isToday
                        ? null
                        : Border.all(color: tint == null ? Colors.transparent : p.border.withValues(alpha: 0.6)),
                  ),
                  alignment: Alignment.center,
                  child: dayText,
                ),
              ),
            ),
          );
        });
  }
}
