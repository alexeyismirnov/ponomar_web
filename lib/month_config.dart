import 'package:flutter/material.dart';

class MonthViewConfig extends StatefulWidget {
  final bool shortLabels;
  final bool sharing;
  final String lang;
  final bool highlightToday;
  final Widget child;

  late MonthViewConfigState myState;

  MonthViewConfig(
      {required this.lang,
        required this.child,
        this.shortLabels = false,
        this.sharing = false,
        this.highlightToday = true});

  @override
  MonthViewConfigState createState() {
    myState = MonthViewConfigState();
    return myState;
  }

  static MonthViewConfigState? of(BuildContext context) =>
      context.findAncestorWidgetOfExactType<MonthViewConfig>()?.myState;
}

class MonthViewConfigState extends State<MonthViewConfig> {
  late double cellWidth, cellHeight, containerWidth;
  bool get shortLabels => widget.shortLabels;
  String get lang => widget.lang;
  bool get highlightToday => widget.highlightToday;
  bool get sharing => widget.sharing;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = widget.sharing ? false : screenWidth >= 600;

    if (isTablet) {
      cellWidth = 56.0;
      containerWidth = 56.0 * 7;
    } else {
      cellWidth = 44.0;
      containerWidth = 44.0 * 7;
    }

    cellHeight = cellWidth;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
