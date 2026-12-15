import 'package:telegram_web_app/telegram_web_app.dart';

/// True when running inside a Telegram Mini App.
bool isTelegramMiniApp() {
  try {
    return TelegramWebApp.instance.isSupported;
  } catch (_) {
    return false;
  }
}

/// Whether Telegram is in dark mode (false when unavailable).
bool telegramIsDark() {
  try {
    return TelegramWebApp.instance.colorScheme == TelegramColorScheme.dark;
  } catch (_) {
    return false;
  }
}
