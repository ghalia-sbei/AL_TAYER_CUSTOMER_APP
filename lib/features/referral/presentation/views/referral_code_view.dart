import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/app_snackbar.dart';
import 'package:al_tayer_customer_app/core/widgets/app_text_field.dart';
import 'package:al_tayer_customer_app/features/referral/presentation/view_models/referral/referral_cubit.dart';
import 'package:al_tayer_customer_app/features/referral/presentation/view_models/referral/referral_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

class ReferralCodeView extends StatefulWidget {
  const ReferralCodeView({super.key});

  @override
  State<ReferralCodeView> createState() => _ReferralCodeViewState();
}

class _ReferralCodeViewState extends State<ReferralCodeView> {
  late final TextEditingController _codeController;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<ReferralCubit>();
    _codeController = TextEditingController(
      text: cubit.state.info?.referralCode ?? '',
    );
    cubit.load();
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _shareInvite(String text) async {
    if (text.trim().isEmpty) return;
    final box = context.findRenderObject() as RenderBox?;
    try {
      await Share.share(
        text,
        subject: 'دعوة للانضمام إلى تطبيق الطائر',
        sharePositionOrigin: box == null
            ? null
            : box.localToGlobal(Offset.zero) & box.size,
      );
    } on MissingPluginException {
      await Clipboard.setData(ClipboardData(text: text));
      if (!mounted) return;
      AppSnackbar.show(
        context,
        text: 'أعد تشغيل التطبيق بالكامل ثم حاول المشاركة مرة أخرى',
        type: AppSnackbarType.warning,
      );
    }
  }

  Future<void> _copyCode(String code) async {
    if (code.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: code));
    if (!mounted) return;
    AppSnackbar.show(
      context,
      text: 'تم نسخ رمز الدعوة',
      type: AppSnackbarType.success,
    );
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
          child: BlocConsumer<ReferralCubit, ReferralState>(
            listenWhen: (previous, current) =>
                previous.info?.referralCode != current.info?.referralCode ||
                previous.status != current.status ||
                previous.errorMessage != current.errorMessage,
            listener: (context, state) {
              final code = state.info?.referralCode ?? '';
              if (_codeController.text != code) {
                _codeController.text = code;
              }

              if (state.errorMessage != null &&
                  state.status == ReferralStatus.failure &&
                  state.info != null) {
                AppSnackbar.show(
                  context,
                  text: state.errorMessage!,
                  type: AppSnackbarType.error,
                );
                context.read<ReferralCubit>().clearError();
              }
            },
            builder: (context, state) {
              if (state.isLoading && state.info == null) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state.status == ReferralStatus.failure &&
                  state.info == null) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          state.errorMessage ?? 'تعذر تحميل رمز الدعوة',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.arabicRegular14.copyWith(
                            color: AppColors.gray700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        AppButton(
                          text: 'إعادة المحاولة',
                          type: AppButtonType.primary,
                          size: AppButtonSize.large,
                          isExpanded: false,
                          onPressed: () => context.read<ReferralCubit>().load(),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final info = state.info;
              final rewardAmount = info?.referrerRewardAmountLabel ?? '';
              final friendRewardAmount =
                  info?.newCustomerRewardAmountLabel ?? '';
              final currencyLabel = info?.currencyLabel ?? '';
              final code = info?.referralCode ?? '';
              if (code.isNotEmpty && _codeController.text != code) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (!mounted) return;
                  if (_codeController.text != code) {
                    _codeController.text = code;
                  }
                });
              }

              return SingleChildScrollView(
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
                      'ادعُ أصدقاءك للتطبيق واحصل على $rewardAmount $currencyLabel، وصديقك يحصل على $friendRewardAmount $currencyLabel ككوبونات توصيل عند انضمامه.',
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
                        onTap: () => _copyCode(code),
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
                      onPressed: info == null || code.isEmpty
                          ? null
                          : () => _shareInvite(info.inviteShareText),
                    ),
                    const SizedBox(height: 30),
                    const _HowItWorksBox(),
                  ],
                ),
              );
            },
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
