import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:telegram_web_app/telegram_web_app.dart';
import 'package:easy_localization/easy_localization.dart';

import 'dart:core';
import 'dart:io';

import 'app_shell.dart';
import 'main_page.dart';
import 'library_page.dart';
import 'translations.dart';
import 'restart_widget.dart';
import 'globals.dart';
import 'config_param.dart';
import 'church_fasting.dart';
import 'church_page.dart';
import 'theme/app_theme.dart';
import 'locale_settings.dart';

class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback = (X509Certificate cert, String host, int port) => true;
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  HttpOverrides.global = MyHttpOverrides();

  await ConfigParam.initSharedParams(initFontSize: 22);
  // Persist theme / fasting / language in SharedPreferences (localStorage on web).
  await ThemeController.init();
  // `?lang=` / `?locale=` overrides saved language; otherwise first visit uses browser locale.
  await AppLocales.applyUrlOrInitialLocale();
  await EasyLocalization.ensureInitialized();

  ConfigParamExt.bookmarks = ConfigParam<List<String>>('bookmarks', initValue: []);
  ConfigParamExt.fastingLevel = ConfigParam<int>('fastingLevel', initValue: 0);
  ChurchFasting.fastingLevel = FastingLevel.values[ConfigParamExt.fastingLevel.val()];

  await JSON.load();

  try {
    if (TelegramWebApp.instance.isSupported) {
      await TelegramWebApp.instance.ready();
      await TelegramWebApp.instance.disableVerticalSwipes();
      Future.delayed(const Duration(seconds: 1), TelegramWebApp.instance.expand);
    }
  } catch (e) {
    if (kDebugMode) {
      print("Error happened in Flutter while loading Telegram $e");
    }
    // add delay for 'Telegram not loading sometimes' bug
    await Future.delayed(const Duration(milliseconds: 200));
    main();
    return;
  }

  // Locale resolution (easy_localization + SharedPreferences/localStorage):
  // 1) `?lang=` / `?locale=` URL param (also persisted)
  // 2) saved `locale` from a previous visit
  // 3) otherwise browser/device locale matched against supported list
  // 4) otherwise [AppLocales.fallback]
  // Changing language in the UI calls setLocale() which persists again.
  runApp(EasyLocalization(
      supportedLocales: AppLocales.supported,
      path: 'ui,cal,reading,library',
      assetLoader: DirectoryAssetLoader(basePath: "assets/translations"),
      fallbackLocale: AppLocales.fallback,
      saveLocale: true,
      child: RestartWidget(AppShell(destinations: [
        ShellDestination(
          icon: Icons.calendar_today_outlined,
          selectedIcon: Icons.calendar_today,
          label: 'homepage',
          child: MainPage(),
        ),
        ShellDestination(
          icon: Icons.menu_book_outlined,
          selectedIcon: Icons.menu_book,
          label: 'library',
          child: LibraryPage(),
        ),
        ShellDestination(
          icon: Icons.church_outlined,
          selectedIcon: Icons.church,
          label: 'about_us',
          child: ChurchPage(),
        ),
      ]))));
}
