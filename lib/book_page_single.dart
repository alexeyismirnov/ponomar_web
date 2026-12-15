import 'package:flutter/material.dart';
import 'font_size_dialog.dart';
import 'extensions.dart';
import 'config_param.dart';

typedef WidgetCallback = Widget Function();

class BookPageSingle extends StatefulWidget {
  final String title;
  final WidgetCallback? builder;
  final int? itemCount;
  final NullableIndexedWidgetBuilder? itemBuilder;
  final double padding;
  final bool safeBottom;
  final bool showActions;
  final String? bookmark;

  const BookPageSingle(this.title,
      {this.builder,
      this.itemCount,
      this.itemBuilder,
      this.bookmark,
      this.padding = 15,
      this.safeBottom = true,
      this.showActions = true})
      : assert(builder != null || (itemCount != null && itemBuilder != null));

  @override
  _BookPageSingleState createState() => _BookPageSingleState();
}

class _BookPageSingleState extends State<BookPageSingle> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    // Do not setState on scroll: that rebuilt the whole page (incl. flutter_html
    // re-parsing long liturgical texts) on every frame and made scrolling crawl.
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fontKey = ValueKey(ConfigParam.fontSize.val());

    return Scaffold(
        body: SafeArea(
            bottom: false,
            child: Scrollbar(
                controller: _scrollController,
                child: SafeArea(
                    bottom: widget.safeBottom,
                    child: SelectionArea(
                      child: CustomScrollView(
                          controller: _scrollController,
                          physics: const ClampingScrollPhysics(),
                          slivers: [
                            SliverAppBar(
                              elevation: 0.0,
                              floating: true,
                              toolbarHeight: 50.0,
                              pinned: false,
                              actions: widget.showActions
                                  ? [
                                      IconButton(
                                          icon: const Icon(Icons.zoom_in_outlined, size: 30.0),
                                          onPressed: () => FontSizeDialog()
                                              .show(context)
                                              .then((value) => setState(() {}))),
                                    ]
                                  : [],
                              title: Text(widget.title,
                                  textAlign: TextAlign.left,
                                  style: Theme.of(context).textTheme.titleLarge),
                            ),
                            if (widget.itemBuilder != null)
                              SliverPadding(
                                key: fontKey,
                                padding: EdgeInsets.all(widget.padding),
                                sliver: SliverList(
                                  delegate: SliverChildBuilderDelegate(
                                    widget.itemBuilder!,
                                    childCount: widget.itemCount,
                                  ),
                                ),
                              )
                            else
                              SliverToBoxAdapter(
                                  key: fontKey,
                                  child: Padding(
                                      padding: EdgeInsets.all(widget.padding),
                                      child: widget.builder!()))
                          ]),
                    )))));
  }
}
