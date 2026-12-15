import 'dart:html' as html;

import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_svg/svg.dart';

import 'clipboard.dart';
import 'extensions.dart';
import 'theme/app_theme.dart';

class ChurchPage extends StatelessWidget {
  const ChurchPage({super.key});

  static const _iosStoreUrl =
      'https://apps.apple.com/us/app/orthodox-christian-calendar/id1010208102';
  static const _iosStoreUrlRu =
      'https://apps.apple.com/ru/app/%D0%BF%D1%80%D0%B0%D0%B2%D0%BE%D1%81%D0%BB%D0%B0%D0%B2%D0%BD%D1%8B%D0%B9-%D0%BA%D0%B0%D0%BB%D0%B5%D0%BD%D0%B4%D0%B0%D1%80%D1%8C/id1095609748';
  static const _androidStoreUrl = 'https://appgallery.huawei.com/app/C118744765';
  static const _androidStoreUrlRu = 'https://www.rustore.ru/catalog/app/com.frjonah.ponomar_ru';

  Widget _ornament(BuildContext context) {
    final p = context.palette;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(width: 56, height: 1.5, color: p.gold.withValues(alpha: 0.7)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Transform.rotate(
            angle: 0.785398, // 45 degrees
            child: Container(width: 7, height: 7, color: p.gold),
          ),
        ),
        Container(width: 56, height: 1.5, color: p.gold.withValues(alpha: 0.7)),
      ],
    );
  }

  Widget _storeButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String store,
    required String url,
  }) {
    final p = context.palette;
    return Material(
      color: p.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => html.window.open(url, '_blank'),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: p.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 28, color: p.ink),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: p.muted,
                          letterSpacing: 0.4,
                        ),
                  ),
                  Text(
                    store,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: p.ink,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final wallet = "UQDgCVp1j_4Pi8-2AYvAX5E9YmqsQDiJmhRV7AZ8B9l85Hhl";

    return SafeArea(
      top: false,
      child: Center(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Emblem
                  Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: p.gold.withValues(alpha: 0.65), width: 1.5),
                    ),
                    child: ClipOval(
                      child: Image.asset('assets/images/church_icon.jpg',
                          width: 116, height: 116, fit: BoxFit.cover),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'church_hk'.tr(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: displayFont,
                      fontWeight: FontWeight.w600,
                      fontSize: 26,
                      height: 1.25,
                      color: p.ink,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _ornament(context),
                  const SizedBox(height: 18),
                  Text(
                    'church_info'.tr(),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.65),
                  ),
                  const SizedBox(height: 28),
                  _ornament(context),
                  const SizedBox(height: 18),
                  // Mobile calendar app downloads
                  Text(
                    'mobile_app_title'.tr(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: displayFont,
                      fontWeight: FontWeight.w600,
                      fontSize: 22,
                      height: 1.25,
                      color: p.ink,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'mobile_app_info'.tr(),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: p.muted,
                          height: 1.55,
                        ),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    children: [
                      _storeButton(
                        context,
                        icon: Icons.apple,
                        label: 'download_on'.tr(),
                        store: 'App Store',
                        url: context.languageCode == 'ru' ? _iosStoreUrlRu : _iosStoreUrl,
                      ),
                      _storeButton(
                        context,
                        icon: Icons.shop_outlined,
                        label: 'download_on'.tr(),
                        store: context.languageCode == 'ru' ? 'RuStore' : 'AppGallery',
                        url: context.languageCode == 'ru' ? _androidStoreUrlRu : _androidStoreUrl,
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  _ornament(context),
                  const SizedBox(height: 18),
                  Text(
                    'please_make_donation'.tr(),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: p.muted,
                          height: 1.6,
                        ),
                  ),
                  const SizedBox(height: 22),
                  // Donation wallet card
                  Container(
                    decoration: BoxDecoration(
                      color: p.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: p.border),
                    ),
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [
                        SvgPicture.asset("assets/images/ton_wallet.svg",
                            height: 72, colorFilter: ColorFilter.mode(p.ink, BlendMode.srcIn)),
                        const SizedBox(height: 14),
                        CopyToClipboard(
                          wallet,
                          child: Container(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            decoration: BoxDecoration(
                              color: p.surfaceAlt,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: p.border),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    wallet,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 12.5,
                                      color: p.ink,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Icon(Icons.copy_rounded, size: 18, color: p.muted),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
