import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

import 'config_param.dart';
import 'card_view.dart';
import 'theme/app_theme.dart';

class FontSizeDialog extends StatefulWidget {
  @override
  FontSizeDialogState createState() => FontSizeDialogState();
}

class FontSizeDialogState extends State<FontSizeDialog> {
  double fontSize = ConfigParam.fontSize.val();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return AlertDialog(
      contentPadding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340, minWidth: 260),
        child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SectionLabel('font_size'.tr()),
              const SizedBox(height: 16),
              Row(
                children: [
                  Text('A', style: TextStyle(fontSize: 15, color: p.muted, fontWeight: FontWeight.w600)),
                  Expanded(
                    child: Slider(
                      value: fontSize,
                      min: 18.0,
                      max: 26.0,
                      divisions: 8,
                      label: '${fontSize.round()}',
                      onChanged: (double value) {
                        setState(() => fontSize = value);
                      },
                    ),
                  ),
                  Text('A', style: TextStyle(fontSize: 24, color: p.ink, fontWeight: FontWeight.w600)),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Aa Bb Вв 123',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: displayFont,
                  fontSize: fontSize * 0.8,
                  color: p.ink,
                ),
              ),
            ]),
      ),
      actions: <Widget>[
        Padding(
          padding: const EdgeInsets.only(right: 8, bottom: 8),
          child: FilledButton(
            onPressed: () {
              ConfigParam.fontSize.set(fontSize);
              Navigator.of(context).pop(null);
            },
            child: const Text('OK'),
          ),
        ),
      ],
    );
  }
}
