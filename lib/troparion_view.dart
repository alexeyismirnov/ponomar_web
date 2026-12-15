import 'package:flutter/material.dart';

import 'troparion_model.dart';
import 'config_param.dart';
import 'theme/app_theme.dart';

/// The troparia/kontakia list content, used inside the reading panel.
class TropariaList extends StatelessWidget {
  final List<Troparion> troparia;

  const TropariaList(this.troparia, {super.key});

  Widget buildTroparion(BuildContext context, Troparion t) {
    final p = context.palette;
    final fontSize = ConfigParam.fontSize.val();

    List<Widget> content = [];

    final glas = t.glas ?? "";
    var title = t.title;

    if (glas.isNotEmpty) title += ", $glas";

    content.add(Text.rich(
      TextSpan(
          text: title,
          style: Theme.of(context).textTheme.titleMedium!.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: fontSize + 2,
              color: p.ink)),
      textAlign: TextAlign.center,
    ));

    content.add(const SizedBox(height: 16));

    content.add(Text.rich(TextSpan(children: [
      TextSpan(
          text: "${t.content}\n",
          style: Theme.of(context)
              .textTheme
              .titleMedium!
              .copyWith(fontSize: fontSize, color: p.ink))
    ])));

    return Column(children: content);
  }

  @override
  Widget build(BuildContext context) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final t in troparia) ...[
          buildTroparion(context, t),
          const SizedBox(height: 20),
        ],
      ]);
}
