class OnboardingPageModel {
  const OnboardingPageModel({
    required this.illustrationAsset,
    required this.title,
    required this.description,
  });

  final String illustrationAsset;
  final String title;
  final String description;
}

const List<OnboardingPageModel> onboardingPages = [
  OnboardingPageModel(
    illustrationAsset: 'assets/illustrations/onboarding1.png',
    title: 'على الطاير... منوصّلها',
    description:
        'حدد مكان استلام وتسليم البضائع بكل سهولة، وخلي باقي المهمة والترتيب علينا.',
  ),
  OnboardingPageModel(
    illustrationAsset: 'assets/illustrations/onboarding2.png',
    title: 'كل الرحلة قدامك',
    description: 'تتبع مباشر للسائق وإشعارات بكل خطوة من الاستلام للتسليم.',
  ),
  OnboardingPageModel(
    illustrationAsset: 'assets/illustrations/onboarding3.png',
    title: 'مرونة بكل طلب',
    description:
        'اختار الموعد المناسب، نوع المركبة، وطريقة الدفع بأريحية تامة واللي بتناسبك.',
  ),
];
