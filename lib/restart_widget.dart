import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:easy_localization/easy_localization.dart';

import 'theme/app_theme.dart';
import 'telegram_utils.dart';
import 'reading_panel.dart';

class _CloseReadingPanelIntent extends Intent {
  const _CloseReadingPanelIntent();
}

class RestartWidget extends StatefulWidget {
  final Widget content;
  const RestartWidget(this.content, {super.key});

  @override
  RestartWidgetState createState() => RestartWidgetState();

  static restartApp(BuildContext context) {
    final RestartWidgetState? state = context.findAncestorStateOfType<RestartWidgetState>();
    state?.restartApp();
  }
}

class AppScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
      };
}

class RestartWidgetState extends State<RestartWidget> {
  Key key = UniqueKey();

  void restartApp() {
    Future.delayed(const Duration(milliseconds: 500), () {
      setState(() {
        key = UniqueKey();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeController.notifier,
      builder: (context, mode, _) {
        // Inside Telegram, follow the Telegram color scheme; otherwise honour
        // the user's persisted preference (system / light / dark).
        final effectiveMode =
            isTelegramMiniApp() ? (telegramIsDark() ? ThemeMode.dark : ThemeMode.light) : mode;

        return MaterialApp(
          key: key,
          scrollBehavior: AppScrollBehavior(),
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: effectiveMode,
          localizationsDelegates: context.localizationDelegates,
          supportedLocales: context.supportedLocales,
          locale: context.locale,
          debugShowCheckedModeBanner: false,
          onGenerateTitle: (context) => "title".tr(),
          shortcuts: const <ShortcutActivator, Intent>{
            SingleActivator(LogicalKeyboardKey.escape): _CloseReadingPanelIntent(),
          },
          actions: <Type, Action<Intent>>{
            _CloseReadingPanelIntent: CallbackAction<_CloseReadingPanelIntent>(
              onInvoke: (_) {
                ReadingPanel.handleEscape();
                return null;
              },
            ),
          },
          home: widget.content,
        );
      },
    );
  }
}
