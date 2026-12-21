import 'dart:math' as math;

import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/pages/video/introduction/ugc/widgets/action_item.dart';
import 'package:PiliPlus/pages/video/widgets/video_layout.dart';
import 'package:PiliPlus/pages/video/widgets/video_layout_constraints.dart';
import 'package:PiliPlus/pages/video/widgets/video_split_handle.dart';
import 'package:flutter/foundation.dart' show clampDouble;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void _setTestViewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

Widget _buildSplitTestHarness({
  required Size size,
  required ValueNotifier<double?> previewRatio,
  required VideoSplitMetricsHolder metricsHolder,
  double? splitRatio,
  bool controlsVisible = false,
  bool isFullScreen = false,
  EdgeInsets padding = EdgeInsets.zero,
  required ValueChanged<double> onCommitRatio,
  required VoidCallback onResetRatio,
  Key? playerKey,
  Key? bodyKey,
  Key? handleKey,
}) {
  return MaterialApp(
    home: Center(
      child: SizedBox(
        width: size.width,
        height: size.height,
        child: Builder(
          builder: (context) {
            final colorScheme = ColorScheme.of(context);
            return VideoLayout(
              layoutType: VideoLayoutType.HLH,
              appBar: const ColoredBox(color: Colors.black),
              player: ColoredBox(key: playerKey, color: Colors.blue),
              body: ColoredBox(key: bodyKey, color: Colors.green),
              intro: const ColoredBox(color: Colors.orange),
              handle: VideoSplitHandle(
                key: handleKey,
                controlsVisible: controlsVisible,
                metricsHolder: metricsHolder,
                previewRatio: previewRatio,
                onCommitRatio: onCommitRatio,
                onResetRatio: onResetRatio,
              ),
              overlay: VideoSplitPreviewOverlay(
                previewRatio: previewRatio,
                metricsHolder: metricsHolder,
                colorScheme: colorScheme,
              ),
              splitRatio: splitRatio,
              metricsHolder: metricsHolder,
              padding: padding,
              isVertical: false,
              isPortrait: false,
              isFullScreen: isFullScreen,
            );
          },
        ),
      ),
    ),
  );
}

Widget _buildResponsiveActionRow({
  required double width,
  required int itemCount,
  required double textScale,
}) {
  final labels = const [
    '123.4万',
    '点踩',
    '12.3万',
    '99.9万',
    '缓存',
    '再看',
    '10.2万',
  ].take(itemCount).toList();

  return MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(
        size: Size(width, 200),
        textScaler: TextScaler.linear(textScale),
      ),
      child: Scaffold(
        body: SizedBox(
          width: width,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final minItemWidth = MediaQuery.textScalerOf(context)
                  .scale(48.0)
                  .clamp(48.0, 72.0);
              final minWidth = minItemWidth * itemCount;
              final row = SizedBox(
                height: 48,
                width: math.max(constraints.maxWidth, minWidth),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final label in labels)
                      ActionItem(
                        icon: const Icon(Icons.thumb_up_outlined),
                        text: label,
                        semanticsLabel: label,
                      ),
                  ],
                ),
              );
              if (constraints.maxWidth < minWidth) {
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: row,
                );
              }
              return row;
            },
          ),
        ),
      ),
    ),
  );
}

void main() {
  group('computeVideoSplitLayout', () {
    test('default formula matches exact upstream dimensions', () {
      for (final caseData in const [
        (Size(1280, 800), EdgeInsets.only(top: 24, left: 16, right: 16)),
        (Size(1024, 768), EdgeInsets.zero),
        (Size(700, 500), EdgeInsets.zero),
      ]) {
        final size = caseData.$1;
        final padding = caseData.$2;
        final appBarHeight = padding.top;

        double expectedPlayerWidth =
            clampDouble(size.height / size.width * 1.08, 0.5, 0.7) * size.width;
        double expectedRightWidth = size.width - expectedPlayerWidth;
        if (size.width >= 720) {
          expectedRightWidth = clampDouble(expectedRightWidth, 360, 425);
          expectedPlayerWidth = size.width - expectedRightWidth;
        }
        final expectedPlayerHeight =
            (expectedPlayerWidth - padding.left) / Style.aspectRatio16x9;

        final result = computeVideoSplitLayout(
          maxWidth: size.width,
          maxHeight: size.height,
          padding: padding,
          appBarHeight: appBarHeight,
          isFullScreen: false,
          splitRatio: null,
        );

        expect(result.playerWidth, closeTo(expectedPlayerWidth, 1e-6));
        expect(result.rightWidth, closeTo(expectedRightWidth, 1e-6));
        expect(result.playerHeight, closeTo(expectedPlayerHeight, 1e-6));
      }
    });

    test('clamps custom split ratio to [0.40, 0.75] and keeps 16:9 ratio', () {
      final low = computeVideoSplitLayout(
        maxWidth: 1200,
        maxHeight: 800,
        padding: EdgeInsets.zero,
        appBarHeight: 0,
        isFullScreen: false,
        splitRatio: 0.20,
      );
      expect(low.playerWidth, closeTo(1200 * kMinVideoSplitRatio, 1e-6));
      expect(low.rightWidth, closeTo(1200 * (1 - kMinVideoSplitRatio), 1e-6));
      expect(
        low.playerWidth / low.playerHeight,
        closeTo(Style.aspectRatio16x9, 1e-6),
      );

      final high = computeVideoSplitLayout(
        maxWidth: 1200,
        maxHeight: 800,
        padding: EdgeInsets.zero,
        appBarHeight: 0,
        isFullScreen: false,
        splitRatio: 0.90,
      );
      expect(high.playerWidth, closeTo(1200 * kMaxVideoSplitRatio, 1e-6));
      expect(high.rightWidth, closeTo(1200 * (1 - kMaxVideoSplitRatio), 1e-6));
      expect(
        high.playerWidth / high.playerHeight,
        closeTo(Style.aspectRatio16x9, 1e-6),
      );
    });

    test('clamps maxRatio safely on short viewports', () {
      final result = computeVideoSplitLayout(
        maxWidth: 1200,
        maxHeight: 400,
        padding: EdgeInsets.zero,
        appBarHeight: 20,
        isFullScreen: false,
        splitRatio: 0.75,
      );
      const maxAvailableHeight = 380.0;
      expect(result.playerHeight, lessThanOrEqualTo(maxAvailableHeight + 1e-6));
      expect(
        result.playerWidth,
        lessThanOrEqualTo(maxAvailableHeight * Style.aspectRatio16x9 + 1e-6),
      );
      expect(result.maxRatio, lessThan(kMaxVideoSplitRatio));
      expect(maxAvailableHeight - result.playerHeight, greaterThanOrEqualTo(0));
    });
  });

  group('VideoLayout + VideoSplitHandle (Scheme B)', () {
    testWidgets('places handle outside player and commits only on release', (
      tester,
    ) async {
      _setTestViewport(tester, const Size(1000, 800));
      const playerKey = ValueKey('player');
      const bodyKey = ValueKey('body');
      const handleKey = ValueKey('handle');
      final previewRatio = ValueNotifier<double?>(null);
      final metrics = VideoSplitMetricsHolder();
      addTearDown(previewRatio.dispose);

      double? committedRatio;
      double? activeRatio = 0.60;

      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) => _buildSplitTestHarness(
            size: const Size(1000, 800),
            previewRatio: previewRatio,
            metricsHolder: metrics,
            splitRatio: activeRatio,
            playerKey: playerKey,
            bodyKey: bodyKey,
            handleKey: handleKey,
            onCommitRatio: (ratio) {
              committedRatio = ratio;
              setState(() => activeRatio = ratio);
            },
            onResetRatio: () => setState(() => activeRatio = null),
          ),
        ),
      );

      final initialPlayerRect = tester.getRect(find.byKey(playerKey));
      final handleRect = tester.getRect(find.byKey(handleKey));
      expect(handleRect.width, kVideoSplitHandleSize);
      expect(handleRect.height, kVideoSplitHandleSize);
      expect(handleRect.top, greaterThanOrEqualTo(initialPlayerRect.bottom));

      // Drag left by 100dp -> 0.60 -> 0.50.
      final gesture = await tester.startGesture(handleRect.center);
      await gesture.moveBy(const Offset(-100, 0));
      await tester.pump();

      // Scheme B: previewRatio updates while player does NOT resize mid-drag.
      expect(previewRatio.value, closeTo(0.50, 0.01));
      expect(committedRatio, isNull);
      expect(
        tester.getRect(find.byKey(playerKey)).width,
        closeTo(initialPlayerRect.width, 1e-6),
      );

      // Release commits once and updates player & body preserving 16:9.
      await gesture.up();
      await tester.pumpAndSettle();

      expect(previewRatio.value, isNull);
      expect(committedRatio, closeTo(0.50, 0.01));
      final updatedPlayerRect = tester.getRect(find.byKey(playerKey));
      final updatedBodyRect = tester.getRect(find.byKey(bodyKey));
      expect(updatedPlayerRect.width, closeTo(500, 1.0));
      expect(updatedBodyRect.width, closeTo(500, 1.0));
      expect(
        updatedPlayerRect.width / updatedPlayerRect.height,
        closeTo(Style.aspectRatio16x9, 1e-3),
      );
    });

    testWidgets('double-tap on handle resets ratio to default', (tester) async {
      _setTestViewport(tester, const Size(1000, 800));
      const playerKey = ValueKey('player');
      const handleKey = ValueKey('handle');
      final previewRatio = ValueNotifier<double?>(null);
      final metrics = VideoSplitMetricsHolder();
      addTearDown(previewRatio.dispose);

      var resetCount = 0;
      double? activeRatio = 0.45;

      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) => _buildSplitTestHarness(
            size: const Size(1000, 800),
            previewRatio: previewRatio,
            metricsHolder: metrics,
            splitRatio: activeRatio,
            playerKey: playerKey,
            handleKey: handleKey,
            onCommitRatio: (ratio) => setState(() => activeRatio = ratio),
            onResetRatio: () {
              resetCount++;
              setState(() => activeRatio = null);
            },
          ),
        ),
      );

      final customWidth = tester.getRect(find.byKey(playerKey)).width;
      expect(customWidth, closeTo(450, 1.0));

      await tester.tap(find.byKey(handleKey));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(find.byKey(handleKey));
      await tester.pumpAndSettle();

      expect(resetCount, 1);
      final defaultLayout = computeVideoSplitLayout(
        maxWidth: 1000,
        maxHeight: 800,
        padding: EdgeInsets.zero,
        appBarHeight: 0,
        isFullScreen: false,
      );
      expect(
        tester.getRect(find.byKey(playerKey)).width,
        closeTo(defaultLayout.playerWidth, 1e-6),
      );
    });

    testWidgets('hides and disables handle when player controls are visible', (
      tester,
    ) async {
      _setTestViewport(tester, const Size(1000, 800));
      const handleKey = ValueKey('handle');
      final previewRatio = ValueNotifier<double?>(null);
      final metrics = VideoSplitMetricsHolder();
      addTearDown(previewRatio.dispose);

      double? committedRatio;

      await tester.pumpWidget(
        _buildSplitTestHarness(
          size: const Size(1000, 800),
          previewRatio: previewRatio,
          metricsHolder: metrics,
          splitRatio: 0.60,
          controlsVisible: true,
          handleKey: handleKey,
          onCommitRatio: (ratio) => committedRatio = ratio,
          onResetRatio: () {},
        ),
      );
      await tester.pumpAndSettle();

      final opacityWidget = tester.widget<AnimatedOpacity>(
        find.descendant(
          of: find.byKey(handleKey),
          matching: find.byType(AnimatedOpacity),
        ),
      );
      expect(opacityWidget.opacity, 0.0);

      final ignoreWidget = tester.widget<IgnorePointer>(
        find.descendant(
          of: find.byKey(handleKey),
          matching: find.byType(IgnorePointer),
        ),
      );
      expect(ignoreWidget.ignoring, isTrue);

      await tester.drag(
        find.byKey(handleKey),
        const Offset(-120, 0),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();

      expect(previewRatio.value, isNull);
      expect(committedRatio, isNull);
    });

    testWidgets('dragging outside handle on body or player does not resize', (
      tester,
    ) async {
      _setTestViewport(tester, const Size(1000, 800));
      const playerKey = ValueKey('player');
      const bodyKey = ValueKey('body');
      final previewRatio = ValueNotifier<double?>(null);
      final metrics = VideoSplitMetricsHolder();
      addTearDown(previewRatio.dispose);

      double? committedRatio;

      await tester.pumpWidget(
        _buildSplitTestHarness(
          size: const Size(1000, 800),
          previewRatio: previewRatio,
          metricsHolder: metrics,
          splitRatio: 0.60,
          playerKey: playerKey,
          bodyKey: bodyKey,
          onCommitRatio: (ratio) => committedRatio = ratio,
          onResetRatio: () {},
        ),
      );

      await tester.drag(find.byKey(bodyKey), const Offset(-100, 0));
      await tester.drag(find.byKey(playerKey), const Offset(-100, 0));
      await tester.pumpAndSettle();

      expect(previewRatio.value, isNull);
      expect(committedRatio, isNull);
    });

    testWidgets('fullscreen toggle hides handle and restores custom ratio', (
      tester,
    ) async {
      _setTestViewport(tester, const Size(1000, 800));
      const playerKey = ValueKey('player');
      const handleKey = ValueKey('handle');
      final previewRatio = ValueNotifier<double?>(null);
      final metrics = VideoSplitMetricsHolder();
      addTearDown(previewRatio.dispose);

      var isFullScreen = false;
      late StateSetter outerSetState;

      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            outerSetState = setState;
            return _buildSplitTestHarness(
              size: const Size(1000, 800),
              previewRatio: previewRatio,
              metricsHolder: metrics,
              splitRatio: 0.45,
              isFullScreen: isFullScreen,
              playerKey: playerKey,
              handleKey: handleKey,
              onCommitRatio: (_) {},
              onResetRatio: () {},
            );
          },
        ),
      );

      expect(tester.getRect(find.byKey(playerKey)).width, closeTo(450, 1e-6));
      expect(find.byKey(handleKey), findsOneWidget);

      outerSetState(() => isFullScreen = true);
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byKey(playerKey)).width, closeTo(1000, 1e-6));

      outerSetState(() => isFullScreen = false);
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byKey(playerKey)).width, closeTo(450, 1e-6));
      expect(find.byKey(handleKey), findsOneWidget);
    });
  });

  group('Responsive action row overflow protection', () {
    for (final width in const [220.0, 280.0, 320.0, 480.0]) {
      for (final itemCount in const [7, 6]) {
        testWidgets(
          'no RenderFlex overflow for $itemCount items at width=$width (1.25x text)',
          (tester) async {
            await tester.pumpWidget(
              _buildResponsiveActionRow(
                width: width,
                itemCount: itemCount,
                textScale: 1.25,
              ),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  });
}
