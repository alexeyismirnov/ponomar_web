import 'package:flutter/material.dart';

import 'month_info_container.dart';
import 'month_config.dart';
import 'extensions.dart';

/// Opens the monthly calendar dialog for [date]'s month.
Future<DateTime?> showMonthlyCalendar(BuildContext context, DateTime date) {
  final dialog = Dialog(
    backgroundColor: Colors.transparent,
    insetPadding: const EdgeInsets.all(16),
    child: MonthViewConfig(
      lang: context.languageCode,
      child: MonthInfoContainer(DateTime.utc(date.year, date.month, 1)),
    ),
  );
  return dialog.show<DateTime>(context);
}
