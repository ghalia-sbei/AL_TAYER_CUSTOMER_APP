import 'dart:ui' show PathMetric;

import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Atom order (RTL): waiting → search driver → pickup → delivery → success.
enum OrderProgressBarState {
  canceled,
  waiting,
  orderRejected,
  searchingForDriver,
  driverFoundAndScheduled,
  noDriverFound,
  pendingPickup,
  pendingDelivery,
  pendingSuccess,
  completed,
}

extension OrderProgressBarStateX on OrderProgressBarState {
  /// Asset paths for the 5 atoms, in order.
  List<String> get atomAssets => switch (this) {
    OrderProgressBarState.canceled => const [
      AppAssets.statusAtomWaitingCanceled,
      AppAssets.statusAtomSearchDriverCanceled,
      AppAssets.statusAtomPickupCanceled,
      AppAssets.statusAtomDeliveryCanceled,
      AppAssets.statusAtomSuccessCanceled,
    ],
    OrderProgressBarState.waiting => const [
      AppAssets.statusAtomWaitingDefault,
      AppAssets.statusAtomSearchDriverDefault,
      AppAssets.statusAtomPickupDefault,
      AppAssets.statusAtomDeliveryDefault,
      AppAssets.statusAtomSuccessDefault,
    ],
    OrderProgressBarState.orderRejected => const [
      AppAssets.statusAtomWaitingRejected,
      AppAssets.statusAtomSearchDriverDefault,
      AppAssets.statusAtomPickupDefault,
      AppAssets.statusAtomDeliveryDefault,
      AppAssets.statusAtomSuccessDefault,
    ],
    OrderProgressBarState.searchingForDriver => const [
      AppAssets.statusAtomWaitingCompleted,
      AppAssets.statusAtomSearchDriverDefault,
      AppAssets.statusAtomPickupDefault,
      AppAssets.statusAtomDeliveryDefault,
      AppAssets.statusAtomSuccessDefault,
    ],
    OrderProgressBarState.driverFoundAndScheduled => const [
      AppAssets.statusAtomWaitingCompleted,
      AppAssets.statusAtomSearchDriverCompleted,
      AppAssets.statusAtomPickupDefault,
      AppAssets.statusAtomDeliveryDefault,
      AppAssets.statusAtomSuccessDefault,
    ],
    OrderProgressBarState.noDriverFound => const [
      AppAssets.statusAtomWaitingCompleted,
      AppAssets.statusAtomSearchDriverNotFound,
      AppAssets.statusAtomPickupDefault,
      AppAssets.statusAtomDeliveryDefault,
      AppAssets.statusAtomSuccessDefault,
    ],
    OrderProgressBarState.pendingPickup => const [
      AppAssets.statusAtomWaitingCompleted,
      AppAssets.statusAtomSearchDriverCompleted,
      AppAssets.statusAtomPickupDefault,
      AppAssets.statusAtomDeliveryDefault,
      AppAssets.statusAtomSuccessDefault,
    ],
    OrderProgressBarState.pendingDelivery => const [
      AppAssets.statusAtomWaitingCompleted,
      AppAssets.statusAtomSearchDriverCompleted,
      AppAssets.statusAtomPickupCompleted,
      AppAssets.statusAtomDeliveryDefault,
      AppAssets.statusAtomSuccessDefault,
    ],
    OrderProgressBarState.pendingSuccess => const [
      AppAssets.statusAtomWaitingCompleted,
      AppAssets.statusAtomSearchDriverCompleted,
      AppAssets.statusAtomPickupCompleted,
      AppAssets.statusAtomDeliveryCompleted,
      AppAssets.statusAtomSuccessDefault,
    ],
    OrderProgressBarState.completed => const [
      AppAssets.statusAtomWaitingCompleted,
      AppAssets.statusAtomSearchDriverCompleted,
      AppAssets.statusAtomPickupCompleted,
      AppAssets.statusAtomDeliveryCompleted,
      AppAssets.statusAtomSuccessCompleted,
    ],
  };

  /// Index of the atom that shows the sweeping `primary500` processing border.
  /// `null` when no atom is actively processing.
  int? get processingAtomIndex => switch (this) {
    OrderProgressBarState.waiting => 0,
    OrderProgressBarState.searchingForDriver => 1,
    OrderProgressBarState.pendingPickup => 2,
    OrderProgressBarState.pendingDelivery => 3,
    OrderProgressBarState.pendingSuccess => 4,
    _ => null,
  };
}

class OrderProgressBar extends StatelessWidget {
  const OrderProgressBar({
    super.key,
    required this.state,
    this.atomSize = 44,
    this.lineThickness = 1,
    this.lineSpacing = 4,
  });

  final OrderProgressBarState state;
  final double atomSize;
  final double lineThickness;
  final double lineSpacing;

  @override
  Widget build(BuildContext context) {
    final assets = state.atomAssets;
    final processingIndex = state.processingAtomIndex;
    final connectorColor = state == OrderProgressBarState.canceled
        ? AppColors.error500
        : AppColors.gray200;

    return Row(
      children: [
        for (var i = 0; i < assets.length; i++) ...[
          if (i > 0)
            Expanded(
              child: Container(
                height: lineThickness,
                margin: EdgeInsets.symmetric(horizontal: lineSpacing),
                color: connectorColor,
              ),
            ),
          _StatusAtom(
            asset: assets[i],
            size: atomSize,
            isProcessing: processingIndex == i,
          ),
        ],
      ],
    );
  }
}

class _StatusAtom extends StatelessWidget {
  const _StatusAtom({
    required this.asset,
    required this.size,
    required this.isProcessing,
  });

  final String asset;
  final double size;
  final bool isProcessing;

  @override
  Widget build(BuildContext context) {
    final icon = SvgPicture.asset(asset, width: size, height: size);

    if (!isProcessing) return icon;

    return _ProcessingBorder(size: size, child: icon);
  }
}

/// Sweeps a `primary500` border segment around the atom:
/// bottom-left → top-left → top-right → bottom-right → …
class _ProcessingBorder extends StatefulWidget {
  const _ProcessingBorder({required this.size, required this.child});

  final double size;
  final Widget child;

  @override
  State<_ProcessingBorder> createState() => _ProcessingBorderState();
}

class _ProcessingBorderState extends State<_ProcessingBorder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return CustomPaint(
            foregroundPainter: _SweepingBorderPainter(
              progress: _controller.value,
              color: AppColors.primary500,
              strokeWidth: 2,
              // Matches status-atom SVG corner radius (rx ≈ 8).
              cornerRadius: 8,
              // Roughly two sides so the highlight reads as an L around a corner.
              segmentFraction: 0.42,
            ),
            child: child,
          );
        },
        child: widget.child,
      ),
    );
  }
}

class _SweepingBorderPainter extends CustomPainter {
  const _SweepingBorderPainter({
    required this.progress,
    required this.color,
    required this.strokeWidth,
    required this.cornerRadius,
    required this.segmentFraction,
  });

  final double progress;
  final Color color;
  final double strokeWidth;
  final double cornerRadius;
  final double segmentFraction;

  static const _pi = 3.141592653589793;

  @override
  void paint(Canvas canvas, Size size) {
    final inset = strokeWidth / 2;
    final rect = Rect.fromLTWH(
      inset,
      inset,
      size.width - strokeWidth,
      size.height - strokeWidth,
    );
    final radius = (cornerRadius - inset).clamp(0.0, rect.shortestSide / 2);

    // One continuous rounded-rect contour (arcs included).
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));

    final metrics = path.computeMetrics().first;
    final perimeter = metrics.length;
    final segmentLength = perimeter * segmentFraction;

    // `addRRect` is clockwise from the top edge. Offset to the point just after
    // the bottom-left corner so motion is: BL → TL → TR → BR → …
    final start =
        (_bottomLeftOffset(rect, radius) + progress * perimeter) % perimeter;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    _drawSegment(canvas, metrics, start, segmentLength, perimeter, paint);
  }

  double _bottomLeftOffset(Rect rect, double radius) {
    final straightH = rect.width - 2 * radius;
    final straightV = rect.height - 2 * radius;
    final quarter = (_pi * radius) / 2;

    // top + TR + right + BR + bottom + BL arc → (left, bottom - r)
    return straightH + quarter + straightV + quarter + straightH + quarter;
  }

  void _drawSegment(
    Canvas canvas,
    PathMetric metrics,
    double start,
    double length,
    double perimeter,
    Paint paint,
  ) {
    final end = start + length;
    if (end <= perimeter) {
      canvas.drawPath(metrics.extractPath(start, end), paint);
      return;
    }

    canvas.drawPath(metrics.extractPath(start, perimeter), paint);
    canvas.drawPath(metrics.extractPath(0, end - perimeter), paint);
  }

  @override
  bool shouldRepaint(covariant _SweepingBorderPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.cornerRadius != cornerRadius ||
        oldDelegate.segmentFraction != segmentFraction;
  }
}
