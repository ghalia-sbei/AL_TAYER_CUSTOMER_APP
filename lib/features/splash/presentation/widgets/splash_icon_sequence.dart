import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class SplashIconSequence extends StatefulWidget {
  const SplashIconSequence({
    super.key,
    this.onCompleted,
  });

  final VoidCallback? onCompleted;

  @override
  State<SplashIconSequence> createState() => _SplashIconSequenceState();
}

class _SplashIconSequenceState extends State<SplashIconSequence>
    with SingleTickerProviderStateMixin {
  static const _frameDuration = Duration(milliseconds: 180);

  late final AnimationController _controller;
  late final Animation<double> _frameAnimation;

  @override
  void initState() {
    super.initState();
    final frameCount = AppAssets.splashIconFrames.length;
    _controller = AnimationController(
      vsync: this,
      duration: _frameDuration * frameCount,
    );
    _frameAnimation = Tween<double>(begin: 0, end: frameCount - 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.linear),
    );
    _controller
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          widget.onCompleted?.call();
        }
      })
      ..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _frameAnimation,
      builder: (context, child) {
        final index = _frameAnimation.value.round().clamp(
          0,
          AppAssets.splashIconFrames.length - 1,
        );
        return SvgPicture.asset(
          AppAssets.splashIconFrames[index],
          fit: BoxFit.contain,
        );
      },
    );
  }
}
