import 'dart:async';

import 'package:al_tayer_customer_app/app/di/service_locator.dart';
import 'package:al_tayer_customer_app/app/router/route_names.dart';
import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/features/auth/data/services/auth_session_service.dart';
import 'package:al_tayer_customer_app/features/splash/presentation/widgets/splash_background.dart';
import 'package:al_tayer_customer_app/features/splash/presentation/widgets/splash_logo.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> with TickerProviderStateMixin {
  static const _fallbackTimeout = Duration(seconds: 12);

  late final AnimationController _splashController;
  late final AnimationController _loadingController;

  bool _showLoading = false;
  bool _navigated = false;
  Timer? _fallbackTimer;

  @override
  void initState() {
    super.initState();
    _splashController = AnimationController(vsync: this);
    _loadingController = AnimationController(vsync: this);

    _splashController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _startLoading();
      }
    });
    _loadingController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _goNext();
      }
    });

    _fallbackTimer = Timer(_fallbackTimeout, _goNext);
  }

  @override
  void dispose() {
    _fallbackTimer?.cancel();
    _splashController.dispose();
    _loadingController.dispose();
    super.dispose();
  }

  void _onSplashLoaded(LottieComposition composition) {
    _splashController
      ..duration = composition.duration
      ..forward();
  }

  void _onLoadingLoaded(LottieComposition composition) {
    _loadingController.duration = composition.duration;
    if (_showLoading) {
      _loadingController.forward();
    }
  }

  void _startLoading() {
    if (!mounted || _showLoading) return;
    setState(() => _showLoading = true);
    if (_loadingController.duration != null) {
      _loadingController.forward();
    }
  }

  void _goNext() {
    if (_navigated || !mounted) return;
    _navigated = true;
    _fallbackTimer?.cancel();

    final isAuthenticated = getIt<AuthSessionService>().isAuthenticated;
    context.goNamed(
      isAuthenticated ? RouteNames.home : RouteNames.onboarding,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: AppColors.transparent,
        systemNavigationBarColor: AppColors.primary500,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.primary500,
        body: SplashBackground(
          child: SafeArea(
            child: Column(
              children: [
                const Spacer(flex: 2),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: SplashLogo(
                    controller: _splashController,
                    onLoaded: _onSplashLoaded,
                    onError: _startLoading,
                  ),
                ),
                const Spacer(flex: 2),
                SizedBox(
                  height: 88,
                  child: AnimatedOpacity(
                    opacity: _showLoading ? 1 : 0,
                    duration: const Duration(milliseconds: 280),
                    child: Lottie.asset(
                      AppAssets.loadingAnimation,
                      controller: _loadingController,
                      fit: BoxFit.contain,
                      onLoaded: _onLoadingLoaded,
                      errorBuilder: (context, error, stackTrace) {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          _goNext();
                        });
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
