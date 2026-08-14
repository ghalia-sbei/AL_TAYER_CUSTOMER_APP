import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Custom left-side scroll indicator matching the terms dialog design.
class PrimaryScrollIndicator extends StatefulWidget {
  const PrimaryScrollIndicator({
    super.key,
    required this.controller,
    required this.child,
    this.trackWidth = 2,
    this.thumbWidth = 4,
    this.thumbMinHeight = 48,
  });

  final ScrollController controller;
  final Widget child;
  final double trackWidth;
  final double thumbWidth;
  final double thumbMinHeight;

  @override
  State<PrimaryScrollIndicator> createState() => _PrimaryScrollIndicatorState();
}

class _PrimaryScrollIndicatorState extends State<PrimaryScrollIndicator> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_handleScroll);
  }

  @override
  void didUpdateWidget(covariant PrimaryScrollIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_handleScroll);
      widget.controller.addListener(_handleScroll);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleScroll);
    super.dispose();
  }

  void _handleScroll() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final viewport = constraints.maxHeight;
        final maxScroll = widget.controller.hasClients
            ? widget.controller.position.maxScrollExtent
            : 0.0;
        final offset = widget.controller.hasClients
            ? widget.controller.offset
            : 0.0;
        final contentHeight = viewport + maxScroll;
        final showThumb = maxScroll > 0 && contentHeight > viewport;

        double thumbHeight = widget.thumbMinHeight;
        double thumbTop = 0;
        if (showThumb) {
          thumbHeight = (viewport * viewport / contentHeight)
              .clamp(widget.thumbMinHeight, viewport);
          final trackTravel = viewport - thumbHeight;
          thumbTop = maxScroll == 0 ? 0 : (offset / maxScroll) * trackTravel;
        }

        return Stack(
          children: [
            Positioned.fill(child: widget.child),
            if (showThumb)
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                child: SizedBox(
                  width: widget.thumbWidth,
                  child: Stack(
                    children: [
                      Align(
                        alignment: Alignment.center,
                        child: Container(
                          width: widget.trackWidth,
                          height: double.infinity,
                          color: AppColors.gray200,
                        ),
                      ),
                      Positioned(
                        top: thumbTop,
                        left: 0,
                        right: 0,
                        child: Container(
                          height: thumbHeight,
                          decoration: BoxDecoration(
                            color: AppColors.primary500,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
