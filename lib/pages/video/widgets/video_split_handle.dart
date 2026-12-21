import 'dart:math' as math;

import 'package:PiliPlus/pages/video/widgets/video_layout.dart';
import 'package:flutter/foundation.dart' show clampDouble;
import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:material_ui/material_ui.dart';

const double _kHandleDotDiameter = 9.0;
const double _kHandleDotCenterY = 9.0;

class VideoSplitHandle extends StatefulWidget {
  const VideoSplitHandle({
    super.key,
    required this.controlsVisible,
    required this.metricsHolder,
    required this.previewRatio,
    required this.onCommitRatio,
    required this.onResetRatio,
  });

  final bool controlsVisible;
  final VideoSplitMetricsHolder metricsHolder;
  final ValueNotifier<double?> previewRatio;
  final ValueChanged<double> onCommitRatio;
  final VoidCallback onResetRatio;

  @override
  State<VideoSplitHandle> createState() => _VideoSplitHandleState();
}

class _VideoSplitHandleState extends State<VideoSplitHandle> {
  bool _isPressed = false;
  bool _isDragging = false;
  double _dragStartGlobalX = 0.0;
  double _dragStartPlayerWidth = 0.0;
  bool _hitBoundary = false;

  void _onPanDown(DragDownDetails details) {
    setState(() {
      _isPressed = true;
    });
  }

  void _onPanStart(DragStartDetails details) {
    final metrics = widget.metricsHolder;
    if (metrics.maxWidth <= 0) return;

    setState(() {
      _isDragging = true;
      _isPressed = true;
    });
    _dragStartGlobalX = details.globalPosition.dx;
    _dragStartPlayerWidth = metrics.playerWidth;
    _hitBoundary = false;
    widget.previewRatio.value = clampDouble(
      metrics.playerWidth / metrics.maxWidth,
      metrics.minRatio,
      metrics.maxRatio,
    );
    HapticFeedback.selectionClick();
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (!_isDragging) return;
    final metrics = widget.metricsHolder;
    if (metrics.maxWidth <= 0) return;

    final dx = details.globalPosition.dx - _dragStartGlobalX;
    final rawRatio = (_dragStartPlayerWidth + dx) / metrics.maxWidth;
    final clamped = clampDouble(rawRatio, metrics.minRatio, metrics.maxRatio);

    final atBoundary =
        rawRatio <= metrics.minRatio || rawRatio >= metrics.maxRatio;
    if (atBoundary && !_hitBoundary) {
      _hitBoundary = true;
      HapticFeedback.lightImpact();
    } else if (!atBoundary && _hitBoundary) {
      _hitBoundary = false;
    }

    widget.previewRatio.value = clamped;
  }

  void _onPanEnd(DragEndDetails details) {
    final committed = widget.previewRatio.value;
    widget.previewRatio.value = null;
    setState(() {
      _isDragging = false;
      _isPressed = false;
    });
    _hitBoundary = false;
    if (committed != null) {
      widget.onCommitRatio(committed);
    }
  }

  void _onPanCancel() {
    widget.previewRatio.value = null;
    if (mounted) {
      setState(() {
        _isDragging = false;
        _isPressed = false;
      });
    }
    _hitBoundary = false;
  }

  void _onDoubleTap() {
    widget.previewRatio.value = null;
    setState(() {
      _isDragging = false;
      _isPressed = false;
    });
    _hitBoundary = false;
    HapticFeedback.mediumImpact();
    widget.onResetRatio();
  }

  @override
  void didUpdateWidget(covariant VideoSplitHandle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controlsVisible && !_isDragging && _isPressed) {
      _isPressed = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final isHidden = widget.controlsVisible && !_isDragging;
    final active = _isPressed || _isDragging;

    final dot = AnimatedScale(
      scale: active ? 1.25 : 1.0,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        width: _kHandleDotDiameter,
        height: _kHandleDotDiameter,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: active
              ? colorScheme.primary.withValues(alpha: 0.95)
              : colorScheme.outline.withValues(alpha: 0.45),
          border: Border.all(
            color: colorScheme.surface.withValues(alpha: 0.7),
            width: 1.0,
          ),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: colorScheme.primary.withValues(alpha: 0.28),
                    blurRadius: 6.0,
                    spreadRadius: 2.0,
                  ),
                ]
              : null,
        ),
      ),
    );

    return IgnorePointer(
      ignoring: isHidden,
      child: AnimatedOpacity(
        opacity: isHidden ? 0.0 : 1.0,
        duration: const Duration(milliseconds: 150),
        child: Semantics(
          label: '调整横屏分栏比例手柄，双击恢复默认',
          child: MouseRegion(
            cursor: SystemMouseCursors.resizeLeftRight,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              dragStartBehavior: DragStartBehavior.down,
              onPanDown: _onPanDown,
              onPanStart: _onPanStart,
              onPanUpdate: _onPanUpdate,
              onPanEnd: _onPanEnd,
              onPanCancel: _onPanCancel,
              onDoubleTap: _onDoubleTap,
              child: SizedBox.square(
                dimension: kVideoSplitHandleSize,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left:
                          kVideoSplitHandleLeftInset - _kHandleDotDiameter / 2,
                      top: _kHandleDotCenterY - _kHandleDotDiameter / 2,
                      child: dot,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class VideoSplitPreviewOverlay extends StatelessWidget {
  const VideoSplitPreviewOverlay({
    super.key,
    required this.previewRatio,
    required this.metricsHolder,
    required this.colorScheme,
  });

  final ValueNotifier<double?> previewRatio;
  final VideoSplitMetricsHolder metricsHolder;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: _VideoSplitPreviewPainter(
          previewRatio: previewRatio,
          metricsHolder: metricsHolder,
          colorScheme: colorScheme,
        ),
      ),
    );
  }
}

class _VideoSplitPreviewPainter extends CustomPainter {
  _VideoSplitPreviewPainter({
    required this.previewRatio,
    required this.metricsHolder,
    required this.colorScheme,
  }) : super(repaint: previewRatio);

  final ValueNotifier<double?> previewRatio;
  final VideoSplitMetricsHolder metricsHolder;
  final ColorScheme colorScheme;

  @override
  void paint(Canvas canvas, Size size) {
    final ratio = previewRatio.value;
    if (ratio == null || size.width <= 0 || size.height <= 0) return;

    final padding = metricsHolder.padding;
    final appBarHeight = metricsHolder.appBarHeight;
    final target = computeVideoSplitLayout(
      maxWidth: size.width,
      maxHeight: size.height,
      padding: padding,
      appBarHeight: appBarHeight,
      isFullScreen: false,
      splitRatio: ratio,
    );

    final primary = colorScheme.primary;
    final videoRect = Rect.fromLTWH(
      padding.left,
      appBarHeight,
      math.max(0.0, target.playerWidth - padding.left),
      target.playerHeight,
    );

    final fillPaint = Paint()
      ..color = primary.withValues(alpha: 0.08)
      ..style = PaintingStyle.fill;
    canvas.drawRect(videoRect, fillPaint);

    final borderPaint = Paint()
      ..color = primary.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawRect(videoRect, borderPaint);

    final dividerPaint = Paint()
      ..color = primary.withValues(alpha: 0.75)
      ..strokeWidth = 2.0;
    canvas.drawLine(
      Offset(target.playerWidth, appBarHeight),
      Offset(target.playerWidth, size.height),
      dividerPaint,
    );

    final indicatorCenter = Offset(
      target.playerWidth,
      clampDouble(
        appBarHeight + target.playerHeight + _kHandleDotCenterY,
        0.0,
        size.height,
      ),
    );
    canvas
      ..drawCircle(
        indicatorCenter,
        _kHandleDotDiameter * 0.65,
        Paint()..color = primary,
      )
      ..drawCircle(
        indicatorCenter,
        _kHandleDotDiameter * 0.65,
        Paint()
          ..color = colorScheme.surface.withValues(alpha: 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );

    final textPainter = TextPainter(
      text: TextSpan(
        text: '${(ratio * 100).round()}%',
        style: TextStyle(
          color: colorScheme.onPrimary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    const padH = 8.0;
    const padV = 4.0;
    final badgeWidth = textPainter.width + padH * 2;
    final badgeHeight = textPainter.height + padV * 2;
    final badgeLeft = clampDouble(
      target.playerWidth - badgeWidth / 2,
      8.0,
      math.max(8.0, size.width - badgeWidth - 8.0),
    );
    final badgeTop = clampDouble(
      appBarHeight + target.playerHeight + 24.0,
      appBarHeight + 8.0,
      math.max(appBarHeight + 8.0, size.height - badgeHeight - 8.0),
    );
    final badgeRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(badgeLeft, badgeTop, badgeWidth, badgeHeight),
      const Radius.circular(6.0),
    );
    canvas.drawRRect(
      badgeRect,
      Paint()..color = primary.withValues(alpha: 0.92),
    );
    textPainter.paint(canvas, Offset(badgeLeft + padH, badgeTop + padV));
  }

  @override
  bool shouldRepaint(covariant _VideoSplitPreviewPainter oldDelegate) {
    return oldDelegate.previewRatio != previewRatio ||
        oldDelegate.metricsHolder != metricsHolder ||
        oldDelegate.colorScheme != colorScheme;
  }
}
