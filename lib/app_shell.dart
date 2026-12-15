import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:telegram_web_app/telegram_web_app.dart';

import 'theme/app_theme.dart';
import 'telegram_utils.dart';
import 'calendar_appbar.dart';
import 'locale_settings.dart';
import 'extensions.dart';

class ShellDestination {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final Widget child;

  const ShellDestination({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.child,
  });
}

/// App shell: sidebar navigation on wide screens, floating bottom
/// navigation on narrow screens (phones, Telegram Mini App).
class AppShell extends StatefulWidget {
  final List<ShellDestination> destinations;

  const AppShell({super.key, required this.destinations});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  bool get _inTelegram => isTelegramMiniApp();

  @override
  void initState() {
    super.initState();
    // Blend the Telegram chrome with the app background.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_inTelegram) return;
      final p = context.palette;
      try {
        TelegramWebApp.instance.setBackgroundColor(p.parchment);
        TelegramWebApp.instance.setHeaderColor(p.parchment);
      } catch (_) {}
    });
  }

  void _showFastingSettings() => FastingLevelDialog().show(context);

  void _showLanguageSettings() => const LanguageDialog().show(context);

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final wide = MediaQuery.sizeOf(context).width >= 920;

    final content = SafeArea(
      bottom: false,
      child: IndexedStack(
        index: _index,
        children: [for (final d in widget.destinations) d.child],
      ),
    );

    if (wide) {
      return Scaffold(
        backgroundColor: p.parchment,
        body: Row(
          children: [
            _Sidebar(
              destinations: widget.destinations,
              index: _index,
              onSelected: (i) => setState(() => _index = i),
              onSettings: _showFastingSettings,
              onLanguage: _showLanguageSettings,
              showThemeToggle: !_inTelegram,
            ),
            VerticalDivider(width: 1, thickness: 1, color: p.border),
            Expanded(child: content),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: p.parchment,
      body: Column(
        children: [
          if (!_inTelegram)
            _TopBar(onSettings: _showFastingSettings, onLanguage: _showLanguageSettings),
          Expanded(child: content),
        ],
      ),
      bottomNavigationBar: _BottomBar(
        destinations: widget.destinations,
        index: _index,
        onSelected: (i) => setState(() => _index = i),
      ),
    );
  }
}

/// Brand mark: oxblood rounded square with a gold church glyph.
class BrandMark extends StatelessWidget {
  final double size;
  const BrandMark({super.key, this.size = 44});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [p.accent, Color.lerp(p.accent, Colors.black, 0.35)!],
        ),
        boxShadow: [
          BoxShadow(color: p.shadow, blurRadius: 10, offset: const Offset(0, 3)),
        ],
      ),
      child: Icon(Icons.church, color: p.gold, size: size * 0.58),
    );
  }
}

class BrandWordmark extends StatelessWidget {
  final double fontSize;
  const BrandWordmark({super.key, this.fontSize = 24});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Ponomar',
          style: TextStyle(
            fontFamily: displayFont,
            fontWeight: FontWeight.w700,
            fontSize: fontSize,
            height: 1.0,
            color: p.ink,
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'app_tagline'.tr().toUpperCase(),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: p.gold,
                fontSize: 8.5,
                letterSpacing: 1.4,
              ),
        ),
      ],
    );
  }
}

class _Sidebar extends StatelessWidget {
  final List<ShellDestination> destinations;
  final int index;
  final ValueChanged<int> onSelected;
  final VoidCallback onSettings;
  final VoidCallback onLanguage;
  final bool showThemeToggle;

  const _Sidebar({
    required this.destinations,
    required this.index,
    required this.onSelected,
    required this.onSettings,
    required this.onLanguage,
    required this.showThemeToggle,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Container(
      width: 268,
      color: p.surface,
      padding: const EdgeInsets.fromLTRB(20, 28, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 4),
            child: Row(
              children: [
                BrandMark(size: 46),
                SizedBox(width: 12),
                BrandWordmark(fontSize: 24),
              ],
            ),
          ),
          const SizedBox(height: 32),
          for (var i = 0; i < destinations.length; i++)
            _SidebarItem(
              icon: destinations[i].icon,
              selectedIcon: destinations[i].selectedIcon,
              label: destinations[i].label.tr(),
              selected: i == index,
              onTap: () => onSelected(i),
            ),
          const Spacer(),
          Divider(color: p.border, height: 1),
          const SizedBox(height: 8),
          _SidebarItem(
            icon: Icons.language,
            selectedIcon: Icons.language,
            label: 'language'.tr(),
            selected: false,
            trailing: Text(
              AppLocales.nativeName(context.locale),
              style: Theme.of(context).textTheme.labelMedium?.copyWith(color: p.muted),
            ),
            onTap: onLanguage,
          ),
          _SidebarItem(
            icon: Icons.tune_outlined,
            selectedIcon: Icons.tune,
            label: 'fasting_level'.tr(),
            selected: false,
            onTap: onSettings,
          ),
          if (showThemeToggle) const _ThemeToggleItem(),
        ],
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget? trailing;

  const _SidebarItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final fg = selected ? p.accent : p.muted;

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: selected ? p.accent.withValues(alpha: 0.10) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            child: Row(
              children: [
                Icon(selected ? selectedIcon : icon, size: 22, color: fg),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: selected ? p.accent : p.ink,
                          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                        ),
                  ),
                ),
                if (trailing != null) ...[trailing!, const SizedBox(width: 8)],
                if (selected)
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(color: p.gold, shape: BoxShape.circle),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ThemeToggleItem extends StatelessWidget {
  const _ThemeToggleItem();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeController.notifier,
      builder: (context, mode, _) {
        return _SidebarItem(
          icon: isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          selectedIcon: isDark ? Icons.light_mode : Icons.dark_mode,
          label: 'theme'.tr(),
          selected: false,
          onTap: ThemeController.toggle,
        );
      },
    );
  }
}

class _TopBar extends StatelessWidget {
  final VoidCallback onSettings;
  final VoidCallback onLanguage;
  const _TopBar({required this.onSettings, required this.onLanguage});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Container(
      decoration: BoxDecoration(
        color: p.parchment,
        border: Border(bottom: BorderSide(color: p.border)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          const BrandMark(size: 30),
          const SizedBox(width: 10),
          Text(
            'Ponomar',
            style: TextStyle(
              fontFamily: displayFont,
              fontWeight: FontWeight.w700,
              fontSize: 20,
              color: p.ink,
            ),
          ),
          const Spacer(),
          IconButton(
            tooltip: 'language'.tr(),
            icon: const Icon(Icons.language),
            onPressed: onLanguage,
          ),
          ValueListenableBuilder<ThemeMode>(
            valueListenable: ThemeController.notifier,
            builder: (context, mode, _) {
              final isDark = Theme.of(context).brightness == Brightness.dark;
              return IconButton(
                tooltip: 'theme'.tr(),
                icon: Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
                onPressed: ThemeController.toggle,
              );
            },
          ),
          IconButton(
            tooltip: 'fasting_level'.tr(),
            icon: const Icon(Icons.tune_outlined),
            onPressed: onSettings,
          ),
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  final List<ShellDestination> destinations;
  final int index;
  final ValueChanged<int> onSelected;

  const _BottomBar({
    required this.destinations,
    required this.index,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        border: Border(top: BorderSide(color: p.border)),
      ),
      child: SafeArea(
        top: false,
        child: NavigationBarTheme(
          data: NavigationBarThemeData(
            backgroundColor: Colors.transparent,
            indicatorColor: p.accent.withValues(alpha: 0.14),
            height: 68,
            labelTextStyle: WidgetStateProperty.resolveWith((states) {
              final selected = states.contains(WidgetState.selected);
              return Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: selected ? p.accent : p.muted,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  );
            }),
            iconTheme: WidgetStateProperty.resolveWith((states) {
              final selected = states.contains(WidgetState.selected);
              return IconThemeData(color: selected ? p.accent : p.muted, size: 23);
            }),
          ),
          child: NavigationBar(
            selectedIndex: index,
            onDestinationSelected: onSelected,
            destinations: [
              for (final d in destinations)
                NavigationDestination(
                  icon: Icon(d.icon),
                  selectedIcon: Icon(d.selectedIcon),
                  label: d.label.tr(),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
