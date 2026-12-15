// Basic smoke tests for the design system and app shell pieces.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ponomar_web/theme/app_theme.dart';
import 'package:ponomar_web/card_view.dart';

void main() {
  test('light and dark themes build and expose the palette extension', () {
    for (final theme in [AppTheme.light(), AppTheme.dark()]) {
      final palette = theme.extension<PonomarPalette>();
      expect(palette, isNotNull);
      expect(theme.scaffoldBackgroundColor, palette!.parchment);
      expect(theme.cardTheme.color, palette.surface);
    }
  });

  testWidgets('SectionCard renders its content', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const Scaffold(
          body: SectionCard(
            child: Text('hello'),
          ),
        ),
      ),
    );

    expect(find.text('hello'), findsOneWidget);
  });
}
