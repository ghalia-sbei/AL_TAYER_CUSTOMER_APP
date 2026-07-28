import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/app_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

class ReferralCodeView extends StatefulWidget {
  const ReferralCodeView({super.key});

  @override
  State<ReferralCodeView> createState() => _ReferralCodeViewState();
}

class _ReferralCodeViewState extends State<ReferralCodeView> {
  static const _referralCode = 'RT&WJNSXOE';

  late final TextEditingController _codeController;

  @override
  void initState() {
    super.initState();
    _codeController = TextEditingController(text: _referralCode);
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _copyCode() async {
    await Clipboard.setData(const ClipboardData(text: _referralCode));
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('تم نسخ رمز الدعوة')));
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.white,
        appBar: AppBarTitleBack(
          title: 'دعوة صديق',
          backgroundColor: AppColors.white,
          onBackPressed: () => context.pop(),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: SvgPicture.asset(
                    AppAssets.referralInviteIcon,
                    width: 120,
                    height: 120,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'شارك ووفّر!',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.arabicBold24.copyWith(
                    color: AppColors.gray950,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'ادعُ أصدقاءك للتطبيق واحصل على 200 ل.س ككوبونات توصيل عند انضمامهم.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.arabicRegular14.copyWith(
                    color: AppColors.gray500,
                  ),
                ),
                const SizedBox(height: 20),
                AppTextField(
                  controller: _codeController,
                  state: AppTextFieldState.focused,
                  readOnly: true,
                  showLabel: false,
                  showSupportingText: false,
                  showLeftIcon: true,
                  width: double.infinity,
                  hintText: '',
                  leftIcon: GestureDetector(
                    onTap: _copyCode,
                    behavior: HitTestBehavior.opaque,
                    child: SvgPicture.asset(
                      AppAssets.referralCopyIcon,
                      width: 20,
                      height: 20,
                      colorFilter: const ColorFilter.mode(
                        AppColors.primary500,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                const _OrDivider(),
                const SizedBox(height: 10),
                AppButton(
                  text: 'مشاركة رابط الدعوة',
                  type: AppButtonType.primary,
                  size: AppButtonSize.large,
                  isExpanded: true,
                  showIcon: true,
                  iconPosition: AppButtonIconPosition.right,
                  borderRadius: 12,
                  icon: SvgPicture.asset(
                    AppAssets.shareIcon,
                    width: 16,
                    height: 16,
                    colorFilter: const ColorFilter.mode(
                      AppColors.white,
                      BlendMode.srcIn,
                    ),
                  ),
                  onPressed: () {},
                ),
                const SizedBox(height: 30),
                const _HowItWorksBox(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HowItWorksBox extends StatelessWidget {
  const _HowItWorksBox();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.gray50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary500),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.info_outline,
                  size: 18,
                  color: AppColors.primary500,
                ),
                const SizedBox(width: 8),
                Text(
                  'كيف تعمل؟',
                  style: AppTextStyles.arabicBold14.copyWith(
                    color: AppColors.primary500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const _HowItWorksStep(
              iconAsset: AppAssets.referralMailIcon,
              title: 'شارك رابط الدعوة',
              subtitle: 'ادعُ أي صديق لسا ما استخدم التطبيق من قبل.',
            ),
            const SizedBox(height: 14),
            const _HowItWorksStep(
              iconAsset: AppAssets.referralBoxIcon,
              title: 'أول طلب = مكافأة للطرفين',
              subtitle:
                  'لما يكمل صديقك أول طلب، رح يحصل على كوبونات توصيل وأنت رح تكسب مكافأتك.',
            ),
            const SizedBox(height: 14),
            const _HowItWorksStep(
              iconAsset: AppAssets.referralGiftIcon,
              title: 'المكافأة بتوصلك تلقائياً',
              subtitle: 'رح ينضاف الكوبون إلى محفظتك فور تحقيق شروط العرض.',
            ),
          ],
        ),
      ),
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: AppColors.gray300, height: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            'أو',
            style: AppTextStyles.arabicRegular12.copyWith(
              color: AppColors.gray700,
            ),
          ),
        ),
        const Expanded(child: Divider(color: AppColors.gray300, height: 1)),
      ],
    );
  }
}

class _HowItWorksStep extends StatelessWidget {
  const _HowItWorksStep({
    required this.iconAsset,
    required this.title,
    required this.subtitle,
  });

  final String iconAsset;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SvgPicture.asset(iconAsset, width: 20, height: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.arabicRegular12.copyWith(
                  color: AppColors.primary950,
                ),
              ),
            ),
          ],
        ),
        Text(
          subtitle,
          style: AppTextStyles.arabicRegular10.copyWith(
            color: AppColors.gray700,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}
