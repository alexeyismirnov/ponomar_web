import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:http/http.dart' as http;

import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'church_day.dart';
import 'card_view.dart';
import 'globals.dart';
import 'church_calendar.dart';
import 'church_fasting.dart';
import 'book_cell.dart';
import 'saint_model.dart';
import 'icon_model.dart';
import 'extensions.dart';
import 'calendar_selector.dart';
import 'church_reading.dart';
import 'pericope.dart';
import 'feofan.dart';
import 'troparion_model.dart';
import 'taushev.dart';
import 'zerna.dart';
import 'saints_lives.dart';
import 'theme/app_theme.dart';

/// Scroll with wheel/trackpad/touch, but not mouse-drag — so dragging can
/// extend text selection instead of panning the day view.
class _DayViewScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.stylus,
        PointerDeviceKind.trackpad,
      };
}

class _FeastWidget extends StatelessWidget {
  final ChurchDay d;
  final TextStyle? style;
  final bool translate;

  const _FeastWidget(this.d, {this.style, this.translate = true});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final name = translate ? d.name.tr() : d.name;

    if (d.type == FeastType.great) {
      return Padding(
          padding: const EdgeInsets.only(top: 6, bottom: 2),
          child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
            SvgPicture.asset("assets/images/great.svg", height: 26),
            const SizedBox(width: 10),
            Expanded(
                child: Text(name,
                    style: TextStyle(
                      fontFamily: displayFont,
                      fontWeight: FontWeight.w600,
                      fontSize: 19,
                      height: 1.25,
                      color: p.feast,
                    )))
          ]));
    } else {
      var textStyle = style ??
          Theme.of(context).textTheme.titleMedium!.copyWith(fontWeight: FontWeight.w500);

      if (d.type.name != "none") {
        Color signColor = p.feast;
        if (d.type == FeastType.noSign || d.type == FeastType.sixVerse) {
          signColor = p.muted;
        }

        return Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Padding(
                padding: const EdgeInsets.only(top: 3),
                child: SvgPicture.asset("assets/images/${d.type.name.toLowerCase()}.svg",
                    colorFilter: ColorFilter.mode(signColor, BlendMode.srcIn), height: 13),
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(name, style: textStyle)),
            ]));
      } else {
        return Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Text(name, style: textStyle));
      }
    }
  }
}

class DayView extends StatefulWidget {
  final DateTime date, dateOld;

  DayView({Key? key, required this.date})
      : dateOld = date.subtract(const Duration(days: 13)),
        super(key: key);

  @override
  _DayViewState createState() => _DayViewState();
}

class _DayViewState extends State<DayView> with AutomaticKeepAliveClientMixin {
  DateTime get date => widget.date;
  DateTime get dateOld => widget.dateOld;

  late Cal cal;

  late List<SaintIcon> icons = [];
  late int pageSize;
  late PageController _controller;
  final ScrollController _scrollController = ScrollController();

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    cal = Cal.fromDate(date);
    _controller = PageController(initialPage: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    const itemWidth = 100;
    const padding = 10;

    pageSize = (MediaQuery.of(context).size.width - 4 * padding) ~/ (itemWidth + 10);
    if (pageSize < 1) pageSize = 1;
  }

  Widget _buildDateHero(BuildContext context) {
    final p = context.palette;
    final weekday = DateFormat('EEEE', context.languageCode).format(date);
    final monthDay = DateFormat('d MMMM y', context.languageCode).format(date);
    final oldStyle = DateFormat('d MMMM y', context.languageCode).format(dateOld);

    return Semantics(
      button: true,
      label: '$monthDay',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            CalendarSelector(date).show(context).then((newDate) {
              if (newDate != null) {
                DateChangedNotification(newDate).dispatch(context);
              }
            });
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Day numeral block
                Container(
                  width: 84,
                  height: 92,
                  decoration: BoxDecoration(
                    color: p.accent.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: p.accent.withValues(alpha: 0.25)),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '${date.day}',
                    style: TextStyle(
                      fontFamily: displayFont,
                      fontWeight: FontWeight.w700,
                      fontSize: 52,
                      height: 1,
                      color: p.accent,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        weekday.toUpperCase(),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: p.gold,
                              fontSize: 11,
                              letterSpacing: 1.8,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        monthDay,
                        style: TextStyle(
                          fontFamily: displayFont,
                          fontWeight: FontWeight.w600,
                          fontSize: 26,
                          height: 1.15,
                          color: p.ink,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '$oldStyle ${"old_style".tr()}',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: p.muted),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.calendar_month_outlined, size: 22, color: p.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWeekAndFeasts(BuildContext context) {
    final p = context.palette;
    var list = [cal.getWeekDescription(date), cal.getToneDescription(date)];
    var weekDescr = list.whereType<String>().join('  ·  ');
    var dayDescr = cal.getDayDescription(date);

    if (weekDescr.isEmpty && dayDescr.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (weekDescr.isNotEmpty)
          Text(weekDescr,
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(color: p.muted, fontWeight: FontWeight.w600)),
        if (weekDescr.isNotEmpty && dayDescr.isNotEmpty) const SizedBox(height: 8),
        ...dayDescr.map((d) => _FeastWidget(d)),
      ],
    );
  }

  Widget _buildFasting(BuildContext context) {
    final p = context.palette;

    return FutureBuilder<FastingModel>(
        future: ChurchFasting.forDate(date, context.languageCode),
        builder: (BuildContext context, AsyncSnapshot<FastingModel> snapshot) {
          if (!snapshot.hasData) return const SizedBox(height: 44);
          final fasting = snapshot.data!;

          String? comment = JSON.fastingComments[context.countryCode]?[fasting.description];

          return Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: comment != null ? () => PopupComment(comment).show(context) : null,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: p.surfaceAlt,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: SvgPicture.asset("assets/images/${fasting.type.icon}", height: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        fasting.description.tr(),
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ),
                    if (comment != null)
                      Icon(Icons.article_outlined, size: 20, color: p.accent),
                  ],
                ),
              ),
            ),
          );
        });
  }

  Widget _buildIcons(BuildContext context) {
    final p = context.palette;

    return FutureBuilder<List<SaintIcon>>(
        future: IconModel.fetch(date),
        builder: (BuildContext context, AsyncSnapshot<List<SaintIcon>> snapshot) {
          if (!snapshot.hasData) return const SizedBox.shrink();
          if (icons.isEmpty) {
            icons = List<SaintIcon>.from(snapshot.data!);
          }
          if (icons.isEmpty) return const SizedBox.shrink();

          Widget iconPage(int page) {
            final newItems =
                icons.sublist(page * pageSize, min((page + 1) * pageSize, icons.length));

            return Row(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.center,
                children: newItems
                    .map<Widget>((s) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              if (context.languageCode == 'ru' && s.name.isNotEmpty) {
                                PopupComment(s.name).show(context);
                              }
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: p.border),
                                color: p.surfaceAlt,
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Image.asset(
                                'assets/icons/${s.id}.jpg',
                                height: 104.0,
                                width: 84,
                                fit: BoxFit.cover,
                              ),
                            ))))
                    .toList());
          }

          final pageCount = (icons.length - 1) ~/ pageSize + 1;

          return SizedBox(
            height: 112,
            child: PageView.builder(
                controller: _controller,
                itemCount: pageCount,
                itemBuilder: (BuildContext context, int index) => iconPage(index)),
          );
        });
  }

  Future<List<Saint>> fetchSaints(DateTime d) async {
    final url = "https://$hostURL/saints/${context.countryCode}/${d.day}/${d.month}/${d.year}";

    try {
      final r = await http.get(Uri.parse(url));

      if (r.statusCode == 200) {
        final data = utf8.decode(r.bodyBytes);
        return (jsonDecode(data) as List<dynamic>).map<Saint>((b) => Saint.fromJson(b)).toList();
      } else {
        throw Exception('Failed to load ');
      }
    } catch (e) {
      print(e);
      return [];
    }
  }

  Widget _buildReading() {
    final reading = ChurchReading.forDate(date);
    List<Widget> content = [];

    for (final r in reading) {
      content.add(ReadingView(r));
    }

    if (context.languageCode != "zh") {
      content.add(FeofanView(date));
      content.add(SaintsLivesView(date));
    }

    if (context.languageCode == "ru") {
      if (date.weekday == DateTime.sunday) {
        for (final r in reading) {
          content.add(TaushevView(r));
        }
      }

      if (Cal.getGreatFeast(date).isEmpty &&
          date.weekday != DateTime.sunday &&
          reading.length == 1) {
        content.add(ZernaView(date));
      }
    }

    if (context.languageCode != "zh") {
      content.add(const SizedBox(height: 4));
      content.add(TroparionWidget(date));
    }

    return CardWithTitle(
        title: "Reading of the day",
        content: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: content));
  }

  Widget _buildSaints() {
    return FutureBuilder<List<Saint>>(
        future: fetchSaints(date),
        builder: (BuildContext context, AsyncSnapshot<List<Saint>> snapshot) {
          if (!snapshot.hasData) return const SizedBox.shrink();
          final saints = List<Saint>.from(snapshot.data!);
          if (saints.isEmpty) return const SizedBox.shrink();

          return CardWithTitle(
              title: "Memory of saints",
              // One SelectionArea so drag can select across multiple saint lines.
              // Reading rows stay clickable via SelectionContainer.disabled on tiles.
              content: SelectionArea(
                  child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: saints
                          .map((s) => _FeastWidget(ChurchDay.fromSaint(s),
                              style: Theme.of(context).textTheme.bodyLarge, translate: false))
                          .toList())));
        });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin

    final p = context.palette;
    final weekAndFeasts = _buildWeekAndFeasts(context);

    return ScrollConfiguration(
      behavior: _DayViewScrollBehavior(),
      child: Scrollbar(
        controller: _scrollController,
        child: SingleChildScrollView(
            controller: _scrollController,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 780),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                  child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Hero card: date, fasting, feasts, icons
                        SectionCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildDateHero(context),
                              Divider(height: 24, color: p.border),
                              _buildFasting(context),
                              if (weekAndFeasts is! SizedBox) ...[
                                Divider(height: 24, color: p.border),
                                weekAndFeasts,
                              ],
                              const SizedBox(height: 12),
                              _buildIcons(context),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        SelectionContainer.disabled(child: _buildReading()),
                        const SizedBox(height: 14),
                        _buildSaints(),
                      ]),
                ),
              ),
            )),
      ),
    );
  }
}
