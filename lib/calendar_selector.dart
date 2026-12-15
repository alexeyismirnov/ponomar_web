import 'package:flutter/material.dart';

import 'package:easy_localization/easy_localization.dart';

import 'month_info_container.dart';
import 'month_config.dart';
import 'selector_dialog.dart';
import 'extensions.dart';

class CalendarSelector extends StatelessWidget {
  final DateTime date;
  CalendarSelector(this.date);

  @override
  Widget build(BuildContext context) => SelectorDialog(title: 'calendar', content: [
        SelectorOption(
          icon: Icons.today_outlined,
          label: 'today'.tr(),
          onTap: () {
            final d = DateTime.now();
            Navigator.pop(context, DateTime.utc(d.year, d.month, d.day));
          },
        ),
        SelectorOption(
          icon: Icons.calendar_month_outlined,
          label: 'monthly'.tr(),
          onTap: () {
            var dialog = Dialog(
                backgroundColor: Colors.transparent,
                insetPadding: const EdgeInsets.all(16),
                child: MonthViewConfig(
                    lang: context.languageCode,
                    child: MonthInfoContainer(DateTime.utc(date.year, date.month, 1))));

            dialog.show(context).then((date) => Navigator.pop(context, date));
          },
        ),
      ]);
}
