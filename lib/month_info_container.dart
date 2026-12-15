import 'package:flutter/material.dart';
import 'package:jiffy/jiffy.dart';
import 'package:easy_localization/easy_localization.dart';

import 'church_fasting.dart';
import 'month_cell.dart';
import 'month_config.dart';
import 'month_view.dart';
import 'extensions.dart';
import 'theme/app_theme.dart';

class MonthInfoContainer extends StatefulWidget {
  final DateTime initialDate;
  const MonthInfoContainer(this.initialDate);

  @override
  _MonthInfoContainerState createState() => _MonthInfoContainerState();
}

class _MonthInfoContainerState extends State<MonthInfoContainer> {
  static const initialPage = 100000;
  late PageController _controller;

  late String title;
  bool showInfo = false;

  @override
  void initState() {
    super.initState();

    _controller = PageController(initialPage: initialPage);
    updateTitle();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void updateTitle([int index = initialPage]) {
    final currentDate =
        Jiffy.parseFromDateTime(widget.initialDate).add(months: index - initialPage);

    setState(() {
      title = currentDate.format(pattern: "LLLL yyyy").capitalize();
    });
  }

  void _shiftMonth(int delta) {
    final page = (_controller.page ?? initialPage.toDouble()).round() + delta;
    _controller.animateToPage(page,
        duration: const Duration(milliseconds: 280), curve: Curves.easeOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    const spacer = SizedBox(height: 12);
    final config = MonthViewConfig.of(context)!;

    final content = SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      child: Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        // Header: prev / title / next / info
        Row(
          children: [
            Visibility(
              visible: !showInfo,
              maintainSize: true,
              maintainState: true,
              maintainAnimation: true,
              child: IconButton(
                onPressed: () => _shiftMonth(-1),
                icon: const Icon(Icons.chevron_left_rounded),
                iconSize: 26,
                tooltip: '',
                style: IconButton.styleFrom(foregroundColor: p.ink),
              ),
            ),
            Expanded(
              child: Text(
                showInfo ? 'info'.tr() : title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: displayFont,
                  fontWeight: FontWeight.w600,
                  fontSize: 21,
                  color: p.ink,
                ),
              ),
            ),
            Visibility(
              visible: !showInfo,
              maintainSize: true,
              maintainState: true,
              maintainAnimation: true,
              child: IconButton(
                onPressed: () => _shiftMonth(1),
                icon: const Icon(Icons.chevron_right_rounded),
                iconSize: 26,
                style: IconButton.styleFrom(foregroundColor: p.ink),
              ),
            ),
            IconButton(
              onPressed: () => setState(() => showInfo = !showInfo),
              icon: Icon(showInfo ? Icons.close_rounded : Icons.info_outline_rounded),
              iconSize: 22,
              style: IconButton.styleFrom(foregroundColor: p.muted),
            ),
          ],
        ),
        const SizedBox(height: 4),
        if (!showInfo) ...[
          WeekdaysView(),
          spacer,
        ],
        SizedBox(
            width: config.containerWidth,
            height: showInfo ? null : config.cellHeight * 6 + 8,
            child: showInfo
                ? SingleChildScrollView(
                    child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: FastingModel.types
                                .map<Widget>((t) => Padding(
                                    padding:
                                        const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
                                    child: Row(children: [
                                      Container(
                                          width: 26,
                                          height: 26,
                                          decoration: BoxDecoration(
                                            color: t.color.withValues(alpha: 0.85),
                                            borderRadius: BorderRadius.circular(7),
                                            border: Border.all(color: p.border),
                                          )),
                                      const SizedBox(width: 12),
                                      Expanded(
                                          child: Text(t.description.tr(),
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium
                                                  ?.copyWith(color: p.ink)))
                                    ])))
                                .toList())))
                : PageView.builder(
                    key: const PageStorageKey("monthview"),
                    controller: _controller,
                    onPageChanged: (page) => updateTitle(page),
                    itemBuilder: (BuildContext context, int index) {
                      final cd = Jiffy.parseFromDateTime(widget.initialDate)
                          .add(months: index - initialPage)
                          .dateTime;

                      return Align(
                          alignment: Alignment.topCenter,
                          child: MonthView(DateTime.utc(cd.year, cd.month, cd.day),
                              cellBuilder: (date) => MonthViewCell(date)));
                    })),
      ],
      ),
    );

    return Container(
      width: config.containerWidth + 28,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: p.border),
        boxShadow: [
          BoxShadow(color: p.shadow, blurRadius: 24, offset: const Offset(0, 10)),
        ],
      ),
      child: content,
    );
  }
}
