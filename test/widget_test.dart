import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:shwe_tin/core/common/widgets/change_badge.dart';
import 'package:shwe_tin/core/theme/app_theme.dart';

void main() {
  testWidgets('ChangeBadge renders a positive movement', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const Scaffold(
          body: ChangeBadge(change: 2500, percent: 0.24, currency: 'MMK'),
        ),
      ),
    );

    expect(find.byIcon(Icons.trending_up_rounded), findsOneWidget);
    expect(find.textContaining('+2,500 MMK'), findsOneWidget);
    expect(find.textContaining('+0.24%'), findsOneWidget);
  });
}
