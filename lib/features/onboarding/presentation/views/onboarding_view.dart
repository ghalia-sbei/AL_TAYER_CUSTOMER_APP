import 'package:al_tayer_customer_app/app/router/route_names.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/features/onboarding/presentation/models/onboarding_page_model.dart';
import 'package:al_tayer_customer_app/features/onboarding/presentation/widgets/onboarding_page.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class OnboardingView extends StatefulWidget {
  const OnboardingView({super.key});
  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  final PageController _pageController = PageController();

  int _currentPage = 0;

  bool get _isFirstPage => _currentPage == 0;

  bool get _isLastPage => _currentPage == onboardingPages.length - 1;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToNextPage() {
    if (_isLastPage) {
      context.goNamed(RouteNames.login);
      return;
    }

    _pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _goToPreviousPage() {
    if (_isFirstPage) return;

    _pageController.previousPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _skipOnboarding() {
    context.goNamed(RouteNames.login);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.gray100,
        appBar: _isLastPage
            ? const AppBarLogoOnly()
            : AppBarOnboarding(onSkip: _skipOnboarding),
        body: SafeArea(
          child: PageView.builder(
            controller: _pageController,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: onboardingPages.length,
            onPageChanged: (page) {
              setState(() => _currentPage = page);
            },
            itemBuilder: (context, index) {
              final page = onboardingPages[index];

              return OnboardingPage(
                page: page,
                pageIndex: index,
                pageCount: onboardingPages.length,
                showBackButton: index > 0,
                primaryButtonText: index == onboardingPages.length - 1
                    ? 'يلا نبلش'
                    : 'كمّل',
                onPrimaryPressed: _goToNextPage,
                onBackPressed: _goToPreviousPage,
              );
            },
          ),
        ),
      ),
    );
  }
}
