import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/features/splash/presentation/widgets/splash_icon_sequence.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class SplashLogo extends StatelessWidget {
  const SplashLogo({
    super.key,
    required this.controller,
    required this.onLoaded,
    this.onError,
  });

  final AnimationController controller;
  final void Function(LottieComposition composition) onLoaded;
  final VoidCallback? onError;

  @override
  Widget build(BuildContext context) {
    return Lottie.asset(
      AppAssets.splashAnimation,
      controller: controller,
      fit: BoxFit.contain,
      onLoaded: onLoaded,
      errorBuilder: (context, error, stackTrace) {
        return SplashIconSequence(onCompleted: onError);
      },
    );
  }
}
