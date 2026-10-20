import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:shwe_tin/core/common/widgets/gold_shimmer.dart';
import 'package:shwe_tin/core/common/widgets/skeleton_switcher.dart';
import 'package:shwe_tin/core/theme/app_theme.dart';
import 'package:shwe_tin/features/designs/presentation/widgets/design_grid_skeleton.dart';
import 'package:shwe_tin/features/prices/presentation/widgets/home_price_skeleton.dart';
import 'package:shwe_tin/features/shops/presentation/widgets/shop_list_skeleton.dart';

void main() {
  Future<void> pumpSkeleton(
    WidgetTester tester,
    Widget skeleton, {
    Size size = const Size(390, 844),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: skeleton,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 120));
  }

  testWidgets('ShimmerBox uses the onyx base in dark mode', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const Scaffold(body: ShimmerBox(height: 12)),
      ),
    );

    final container = tester.widget<Container>(
      find
          .descendant(
            of: find.byType(ShimmerBox),
            matching: find.byType(Container),
          )
          .first,
    );
    final decoration = container.decoration! as BoxDecoration;

    expect(decoration.color, const Color(0xFF1A1A1A));
    expect(container.constraints, BoxConstraints.tightFor(height: 12));
  });

  testWidgets('ShimmerBox uses the warm ivory base in light mode', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(
          body: ShimmerBox(
            width: 48,
            height: 12,
            borderRadius: BorderRadius.all(Radius.circular(4)),
          ),
        ),
      ),
    );

    final container = tester.widget<Container>(
      find
          .descendant(
            of: find.byType(ShimmerBox),
            matching: find.byType(Container),
          )
          .first,
    );
    final decoration = container.decoration! as BoxDecoration;

    expect(decoration.color, const Color(0xFFEAE6DF));
    expect(
      container.constraints,
      BoxConstraints.tightFor(width: 48, height: 12),
    );
    expect(decoration.borderRadius, const BorderRadius.all(Radius.circular(4)));
  });

  testWidgets('HomePriceSkeleton lays out on a phone without overflow', (
    tester,
  ) async {
    await pumpSkeleton(tester, const HomePriceSkeleton());

    expect(find.byType(GoldShimmer), findsOneWidget);
    expect(find.byType(ShimmerBox), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('DesignGridSkeleton lays out six cards without overflow', (
    tester,
  ) async {
    await pumpSkeleton(tester, const DesignGridSkeleton());

    expect(find.byType(GoldShimmer), findsOneWidget);
    expect(find.byType(ShimmerBox), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ShopListSkeleton lays out four cards without overflow', (
    tester,
  ) async {
    await pumpSkeleton(tester, const ShopListSkeleton());

    expect(find.byType(GoldShimmer), findsOneWidget);
    expect(find.byType(ShimmerBox), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('skeleton layouts survive a narrow 320px viewport', (
    tester,
  ) async {
    const smallPhone = Size(320, 700);

    await pumpSkeleton(tester, const HomePriceSkeleton(), size: smallPhone);
    expect(tester.takeException(), isNull);

    await pumpSkeleton(tester, const DesignGridSkeleton(), size: smallPhone);
    expect(tester.takeException(), isNull);

    await pumpSkeleton(tester, const ShopListSkeleton(), size: smallPhone);
    expect(tester.takeException(), isNull);
  });

  testWidgets('SkeletonSwitcher holds the skeleton for 700ms then fades', (
    tester,
  ) async {
    final loading = ValueNotifier<bool>(true);
    addTearDown(loading.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ValueListenableBuilder<bool>(
            valueListenable: loading,
            builder: (context, value, _) {
              return SkeletonSwitcher(
                loading: value,
                skeleton: const Text('skeleton'),
                child: const Text('content'),
              );
            },
          ),
        ),
      ),
    );

    expect(find.text('skeleton'), findsOneWidget);

    loading.value = false;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('skeleton'), findsOneWidget);
    expect(find.text('content'), findsNothing);

    await tester.pump(const Duration(milliseconds: 450));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('content'), findsOneWidget);
    expect(find.text('skeleton'), findsNothing);
  });
}
