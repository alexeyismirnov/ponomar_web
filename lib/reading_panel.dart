import 'package:flutter/material.dart';

import 'book_page_single.dart';
import 'font_size_dialog.dart';
import 'extensions.dart';
import 'theme/app_theme.dart';

/// Shows long-form reading content in the most appropriate container for the
/// screen size:
///
/// * Wide screens (>= 920px): a side panel overlay slides in from the right.
///   The calendar stays visible (dimmed) behind it, so the reading feels like
///   part of the calendar flow instead of a separate app page.
/// * Narrow screens (phones, Telegram Mini App): a full-screen route, which
///   is the platform convention for compact layouts.
class ReadingPanel {
  static const double wideBreakpoint = 920;

  static VoidCallback? _escapeHandler;

  /// Invoked by the global Escape shortcut (see restart_widget.dart).
  static void handleEscape() => _escapeHandler?.call();

  static void show(
    BuildContext context, {
    required String title,
    required Widget Function() builder,
    bool showActions = true,
  }) {
    final wide = MediaQuery.sizeOf(context).width >= wideBreakpoint;

    if (!wide) {
      BookPageSingle(title, builder: builder, showActions: showActions).push(context);
      return;
    }

    final overlay = Overlay.of(context, rootOverlay: true);
    late OverlayEntry entry;

    entry = OverlayEntry(
      builder: (_) => _ReadingPanelOverlay(
        title: title,
        builder: builder,
        showActions: showActions,
        onDismissed: entry.remove,
      ),
    );

    overlay.insert(entry);
  }
}

class _ReadingPanelOverlay extends StatefulWidget {
  final String title;
  final Widget Function() builder;
  final bool showActions;
  final VoidCallback onDismissed;

  const _ReadingPanelOverlay({
    required this.title,
    required this.builder,
    required this.showActions,
    required this.onDismissed,
  });

  @override
  State<_ReadingPanelOverlay> createState() => _ReadingPanelOverlayState();
}

class _ReadingPanelOverlayState extends State<_ReadingPanelOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
      reverseDuration: const Duration(milliseconds: 210),
    )..forward();
    ReadingPanel._escapeHandler = _close;
  }

  @override
  void dispose() {
    if (ReadingPanel._escapeHandler == _close) {
      ReadingPanel._escapeHandler = null;
    }
    _controller.dispose();
    super.dispose();
  }

  Future<void> _close() async {
    if (_controller.status == AnimationStatus.reverse) return;
    await _controller.reverse();
    widget.onDismissed();
  }

  @override
  Widget build(BuildContext context) {
    // Nested navigator so dialogs (font size, comments, …) stack above this
    // overlay instead of under it on the root navigator.
    return Navigator(
      onGenerateRoute: (settings) => PageRouteBuilder<void>(
        opaque: false,
        pageBuilder: (context, animation, secondaryAnimation) => _buildChrome(context),
      ),
    );
  }

  Widget _buildChrome(BuildContext context) {
    final p = context.palette;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final panelWidth =
        screenWidth >= 1500 ? 560.0 : (screenWidth * 0.44).clamp(430.0, 560.0);

    final slide = Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
        .chain(CurveTween(curve: Curves.easeOutCubic))
        .animate(_controller);

    final scrim = Tween<double>(begin: 0.0, end: 0.45).animate(_controller);

    return Stack(
        children: [
          // Dimmed calendar behind the panel; tap to dismiss.
          Positioned.fill(
            child: FadeTransition(
              opacity: scrim,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _close,
                child: const ColoredBox(color: Colors.black),
              ),
            ),
          ),
          // Side panel
          Positioned(
            top: 0,
            bottom: 0,
            right: 0,
            width: panelWidth,
            child: SlideTransition(
              position: slide,
              child: Material(
                color: p.surface,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border(left: BorderSide(color: p.border)),
                    boxShadow: [
                      BoxShadow(
                          color: p.shadow, blurRadius: 44, offset: const Offset(-10, 0)),
                    ],
                  ),
                  child: SafeArea(
                    left: false,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Header: title + actions
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 12, 8, 10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Text(
                                  widget.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: displayFont,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 21,
                                    height: 1.2,
                                    color: p.ink,
                                  ),
                                ),
                              ),
                              if (widget.showActions)
                                IconButton(
                                  tooltip: 'font_size',
                                  icon: const Icon(Icons.zoom_in_outlined),
                                  iconSize: 23,
                                  style: IconButton.styleFrom(foregroundColor: p.muted),
                                  onPressed: () => FontSizeDialog()
                                      .show(context)
                                      .then((_) => setState(() {})),
                                ),
                              IconButton(
                                tooltip: 'close',
                                icon: const Icon(Icons.close_rounded),
                                iconSize: 24,
                                style: IconButton.styleFrom(foregroundColor: p.ink),
                                onPressed: _close,
                              ),
                            ],
                          ),
                        ),
                        Divider(height: 1, color: p.border),
                        // Scrollable content
                        Expanded(
                          child: Scrollbar(
                            child: SelectionArea(
                              child: SingleChildScrollView(
                                padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                                child: widget.builder(),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
    );
  }
}
