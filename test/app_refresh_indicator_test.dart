import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:shwe_tin/core/common/widgets/app_refresh_indicator.dart';
import 'package:shwe_tin/core/theme/app_pallete.dart';
import 'package:shwe_tin/core/theme/app_theme.dart';

void main() {
  testWidgets('uses the gold & onyx feed styling', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: AppRefreshIndicator(
            onRefresh: () async {},
            child: ListView(
              physics: kFeedScrollPhysics,
              children: const [SizedBox(height: 40)],
            ),
          ),
        ),
      ),
    );

    final indicator = tester.widget<RefreshIndicator>(
      find.byType(RefreshIndicator),
    );
    expect(indicator.color, AppPallete.gold);
    expect(indicator.backgroundColor, const Color(0xFF1E1E1E));
    expect(indicator.displacement, 40.0);
    expect(indicator.strokeWidth, 2.5);

    final list = tester.widget<ListView>(find.byType(ListView));
    expect(list.physics, isA<AlwaysScrollableScrollPhysics>());
    expect(
      (list.physics! as AlwaysScrollableScrollPhysics).parent,
      isA<BouncingScrollPhysics>(),
    );
  });

  testWidgets('short content can still be pulled to refresh', (tester) async {
    var refreshes = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppRefreshIndicator(
            onRefresh: () async {
              refreshes++;
            },
            child: ListView(
              physics: kFeedScrollPhysics,
              children: const [SizedBox(height: 40, child: Text('Short feed'))],
            ),
          ),
        ),
      ),
    );

    await tester.fling(find.text('Short feed'), const Offset(0, 300), 1000);
    await tester.pumpAndSettle();

    expect(refreshes, 1);
  });
}
