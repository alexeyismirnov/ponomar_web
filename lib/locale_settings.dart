import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

import 'config_param.dart';
import 'restart_widget.dart';
import 'selector_dialog.dart';

/// Supported UI locales. Asset folders are `ru-RU`, `en-EN`, `zh-HK`, `zh-CN`.
class AppLocales {
  static const ru = Locale('ru', 'RU');
  static const en = Locale('en', 'EN');
  static const zhHk = Locale('zh', 'HK');
  static const zhCn = Locale('zh', 'CN');

  static const List<Locale> supported = [ru, en, zhHk, zhCn];
  static const Locale fallback = en;

  /// Native name shown in the language picker (not translated).
  static String nativeName(Locale locale) {
    switch (locale.languageCode) {
      case 'ru':
        return 'Русский';
      case 'zh':
        return locale.countryCode?.toUpperCase() == 'CN' ? '简体中文' : '繁體中文';
      default:
        return 'English';
    }
  }

  static bool same(Locale a, Locale b) =>
      a.languageCode == b.languageCode &&
      (a.countryCode ?? '').toUpperCase() == (b.countryCode ?? '').toUpperCase();

  /// Map browser/device locale onto a supported app locale.
  static Locale fromBrowser() {
    final device = WidgetsBinding.instance.platformDispatcher.locale;
    final lang = device.languageCode.toLowerCase();
    final country = (device.countryCode ?? '').toUpperCase();

    if (lang == 'zh' || lang == 'yue') {
      if (country == 'CN' || country == 'SG') return zhCn;
      if (country == 'HK' || country == 'TW' || country == 'MO') return zhHk;
      // Bare "zh" — prefer simplified (mainland).
      return zhCn;
    }

    for (final locale in supported) {
      if (locale.languageCode == lang &&
          (country.isEmpty || locale.countryCode == country)) {
        return locale;
      }
    }
    for (final locale in supported) {
      if (locale.languageCode == lang) return locale;
    }
    return fallback;
  }

  /// Parse `?lang=` / `?locale=` values such as `ru`, `en`, `zh`, `zh-CN`, `zh-HK`, `cn`, `hk`.
  static Locale? parseLangParam(String? raw) {
    if (raw == null) return null;
    final v = raw.trim().toLowerCase().replaceAll('_', '-');
    if (v.isEmpty) return null;

    switch (v) {
      case 'ru':
      case 'ru-ru':
        return ru;
      case 'en':
      case 'en-en':
      case 'en-us':
      case 'en-gb':
        return en;
      case 'zh-hk':
      case 'zh-tw':
      case 'zh-mo':
      case 'zh-hant':
      case 'hk':
      case 'tw':
        return zhHk;
      case 'zh-cn':
      case 'zh-sg':
      case 'zh-hans':
      case 'zh':
      case 'cn':
        return zhCn;
      default:
        return null;
    }
  }

  static Future<void> _saveLocale(Locale locale) async {
    await ConfigParam.prefs.setString('locale', locale.toString());
    ConfigParam.langSelected.set(true);
  }

  /// Persist browser locale on first launch (easy_localization key: `locale`).
  static Future<void> ensureInitialLocaleSaved() async {
    if (ConfigParam.prefs.containsKey('locale')) return;
    await _saveLocale(fromBrowser());
  }

  /// Apply language from the page URL when present (`?lang=` or `?locale=`),
  /// otherwise keep/save the usual first-visit browser locale.
  /// URL param wins over a previously saved preference.
  static Future<void> applyUrlOrInitialLocale() async {
    final params = Uri.base.queryParameters;
    final fromUrl = parseLangParam(params['lang'] ?? params['locale']);
    if (fromUrl != null) {
      await _saveLocale(fromUrl);
      return;
    }
    await ensureInitialLocaleSaved();
  }
}

/// Language picker shown from the sidebar / top bar.
class LanguageDialog extends StatelessWidget {
  const LanguageDialog({super.key});

  Future<void> _select(BuildContext context, Locale locale) async {
    if (!AppLocales.same(context.locale, locale)) {
      await context.setLocale(locale);
      ConfigParam.langSelected.set(true);
    }
    if (!context.mounted) return;
    Navigator.of(context).pop();
    RestartWidget.restartApp(context);
  }

  @override
  Widget build(BuildContext context) {
    final current = context.locale;
    return SelectorDialog(
      title: 'language',
      content: [
        for (final locale in AppLocales.supported)
          SelectorOption(
            icon: Icons.language,
            label: AppLocales.nativeName(locale),
            selected: AppLocales.same(current, locale),
            onTap: () => _select(context, locale),
          ),
      ],
    );
  }
}
