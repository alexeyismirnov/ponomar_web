import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:quiver/time.dart';

import 'month_config.dart';
import 'theme/app_theme.dart';

class WeekdaysView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    var config = MonthViewConfig.of(context)!;
    final p = context.palette;
    var weekdays = <String>[];

    if (config.lang == 'en') {
      weekdays = config.shortLabels
          ? ["S", "M", "T", "W", "T", "F", "S"]
          : ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"];
    } else if (config.lang == 'ru') {
      weekdays = config.shortLabels
          ? ["П", "В", "С", "Ч", "П", "С", "В"]
          : ["ПН", "ВТ", "СР", "ЧТ", "ПТ", "СБ", "ВС"];
    } else if (config.lang == 'zh') {
      weekdays = ["日", "一", "二", "三", "四", "五", "六"];
    }

    // ru calendar starts on Monday (Sunday is the last column); en/zh start on Sunday.
    final sundayIndex = config.lang == 'ru' ? 6 : 0;

    return Row(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(weekdays.length, (i) {
          final isSunday = i == sundayIndex;
          return SizedBox(
              width: config.cellWidth,
              height: 26,
              child: Center(
                  child: Text(weekdays[i].toUpperCase(),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: isSunday ? p.feast : p.muted,
                            fontSize: 11,
                            letterSpacing: 1.2,
                          ))));
        }));
  }
}

typedef MonthCellCallback = Widget Function(DateTime date);

class MonthView extends StatefulWidget {
  final DateTime date;
  final MonthCellCallback cellBuilder;

  const MonthView(this.date, {required this.cellBuilder});

  @override
  MonthViewState createState() => MonthViewState();
}

class MonthViewState extends State<MonthView> {
  DateTime get date => widget.date;
  MonthCellCallback get cellBuilder => widget.cellBuilder;

  @override
  Widget build(BuildContext context) {
    final config = MonthViewConfig.of(context)!;

    final firstDayOfWeek = DateFormat.EEEE(config.lang).dateSymbols.FIRSTDAYOFWEEK + 1;

    final monthStart = DateTime.utc(date.year, date.month, 1);
    final startGap = (monthStart.weekday < firstDayOfWeek)
        ? 7 - (firstDayOfWeek - monthStart.weekday)
        : monthStart.weekday - firstDayOfWeek;

    final totalDays = daysInMonth(date.year, date.month);

    return Wrap(
        children: List<Widget>.generate(
                startGap, (_) => SizedBox(width: config.cellWidth, height: config.cellHeight)) +
            List<Widget>.generate(
                totalDays, (i) => cellBuilder(DateTime.utc(date.year, date.month, i + 1))));
  }
}
