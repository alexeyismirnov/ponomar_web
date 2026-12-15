import 'package:flutter/material.dart';

import 'package:easy_localization/easy_localization.dart';

import 'globals.dart';
import 'church_fasting.dart';
import 'restart_widget.dart';
import 'selector_dialog.dart';

class FastingLevelDialog extends StatelessWidget {
  const FastingLevelDialog({super.key});

  Widget _option(BuildContext context, int index, IconData icon, String labelKey) {
    final selected = ConfigParamExt.fastingLevel.val() == index;
    return SelectorOption(
      icon: icon,
      label: labelKey.tr(),
      selected: selected,
      onTap: () {
        // Persisted via SharedPreferences (localStorage on web).
        ConfigParamExt.fastingLevel.set(index);
        ChurchFasting.fastingLevel = FastingLevel.values[index];
        Navigator.of(context).pop();
        RestartWidget.restartApp(context);
      },
    );
  }

  @override
  Widget build(BuildContext context) => SelectorDialog(
        title: 'fasting_level',
        content: [
          _option(context, 0, Icons.person_outline, 'laymen_fasting'),
          _option(context, 1, Icons.self_improvement, 'monastic_fasting'),
        ],
      );
}
