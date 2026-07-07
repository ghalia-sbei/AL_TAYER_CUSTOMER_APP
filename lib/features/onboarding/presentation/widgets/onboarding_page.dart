import 'package:al_tayer_customer_app/core/widgets/app_onboarding_dialog.dart';
import 'package:al_tayer_customer_app/features/onboarding/presentation/models/onboarding_page_model.dart';
import 'package:flutter/material.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({
    super.key,
    required this.page,
    required this.pageIndex,
    required this.pageCount,
    required this.primaryButtonText,
    required this.onPrimaryPressed,
    required this.showBackButton,
    this.onBackPressed,
  });

  final OnboardingPageModel page;
  final int pageIndex;
  final int pageCount;
  final String primaryButtonText;
  final VoidCallback onPrimaryPressed;
  final bool showBackButton;
  final VoidCallback? onBackPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        children: [
          const SizedBox(height: 40),
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(27),
              child: SizedBox(
                width: 270,
                height: 393,
                child: Image.asset(page.illustrationAsset),
              ),
            ),
          ),

          AppOnboardingDialog(
            currentIndex: pageIndex,
            length: pageCount,
            title: page.title,
            description: page.description,
            primaryButtonText: primaryButtonText,
            showBackButton: showBackButton,
            onPrimaryPressed: onPrimaryPressed,
            onBackPressed: onBackPressed,
          ),

          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
