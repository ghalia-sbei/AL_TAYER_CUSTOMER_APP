import 'package:al_tayer_customer_app/app/router/route_names.dart';
import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

class ReviewOrderView extends StatelessWidget {
  const ReviewOrderView({super.key});

  // TODO: replace with real wallet balance from wallet feature/API.
  static const _walletBalance = 0.0;

  static bool get _isWalletEmpty => _walletBalance <= 0;

  static const _stops = [
    (
      title: 'البناء البديل، شارع الثورة، دمشق',
      subtitle: 'شقة رقم 2 - طابق 9 - 099 999 9999 - عبدالله ادريس',
      iconAsset: AppAssets.pointsPickUpIcon,
    ),
    (
      title: 'برج الاتصالات، دمشق',
      subtitle: 'شقة رقم 15 طابق 4 - 099 999 9999 - عبدالله ادريس',
      iconAsset: AppAssets.pointsMidStopIcon,
    ),
    (
      title: 'مدينة الشباب، كفرسوسة، دمشق',
      subtitle: '099 999 9999',
      iconAsset: AppAssets.pointsDropOffIcon,
    ),
  ];

  static const _orderInfo = [
    ('وقت التعبئة', '22/07/2026 - 02:00 PM'),
    ('نوع المركبة', 'دراجة نارية'),
    ('الحجم المتاح', '0.3*0.3*0.3 متر'),
    ('الوزن المتاح', 'حد أقصى 10 كغ'),
    ('خدمات إضافية', '1 خدمة إضافية'),
    ('عدد الحزم', '1 حزمة'),
    ('الوزن الكلي', 'أقل من 10 كغ'),
  ];

  static const _paymentRows = [
    ('طلب عادي', '50.00 ل.س'),
    ('محطة توقف إضافية', '30.00 ل.س'),
    ('حقيبة حرارية', 'مجاناً'),
  ];

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.gray100,
        appBar: AppBarTitleBack(
          title: 'مراجعة الطلب',
          backgroundColor: AppColors.white,
          onBackPressed: () => context.pop(),
        ),
        body: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                children: [
                  _ReviewSectionCard(
                    title: 'نقاط الشحن و التوقف',
                    iconAsset: AppAssets.mapPointIcon,
                    child: Column(
                      children: [
                        for (var i = 0; i < _stops.length; i++)
                          _StopRow(
                            title: _stops[i].title,
                            subtitle: _stops[i].subtitle,
                            iconAsset: _stops[i].iconAsset,
                            showConnectorAbove: i > 0,
                            showConnectorBelow: i < _stops.length - 1,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _ReviewSectionCard(
                    title: 'معلومات الطلب',
                    iconAsset: AppAssets.customTileDocumentIcon,
                    child: Column(
                      children: [
                        for (var i = 0; i < _orderInfo.length; i++) ...[
                          if (i > 0) const SizedBox(height: 10),
                          _InfoRow(
                            label: _orderInfo[i].$1,
                            value: _orderInfo[i].$2,
                            labelColor: AppColors.gray400,
                            valueColor: AppColors.gray950,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _ReviewSectionCard(
                    title: 'تفاصيل الدفع و التكلفة',
                    iconAsset: AppAssets.deliveryItemDollarIcon,
                    child: Column(
                      children: [
                        for (var i = 0; i < _paymentRows.length; i++) ...[
                          if (i > 0) const SizedBox(height: 10),
                          _InfoRow(
                            label: _paymentRows[i].$1,
                            value: _paymentRows[i].$2,
                            valueColor: AppColors.accent500,
                          ),
                        ],
                        const SizedBox(height: 24),
                        _InfoRow(
                          label: 'المبلغ الكلي',
                          value: '80.00 ل.س',
                          valueColor: AppColors.accent500,
                          isBoldValue: true,
                        ),
                        const SizedBox(height: 10),
                        const _InfoRow(
                          label: 'طريقة الدفع',
                          value: 'محفظة',
                          valueColor: AppColors.accent500,
                          isBoldValue: true,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Material(
              color: AppColors.white,
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + bottomInset),
                child: AppButton(
                  text: _isWalletEmpty
                      ? 'شحن المحفظة و التأكيد'
                      : 'تأكيد الطلب',
                  type: AppButtonType.primary,
                  size: AppButtonSize.large,
                  isExpanded: true,
                  textStyle: AppTextStyles.arabicBold18,
                  onPressed: () {
                    context.pushNamed(RouteNames.receivedOrder);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewSectionCard extends StatelessWidget {
  const _ReviewSectionCard({
    required this.title,
    required this.iconAsset,
    required this.child,
  });

  final String title;
  final String iconAsset;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SvgPicture.asset(iconAsset, width: 16, height: 16),
              const SizedBox(width: 2),
              Expanded(
                child: Text(
                  title,
                  textAlign: TextAlign.right,
                  style: AppTextStyles.arabicBold12.copyWith(
                    color: AppColors.primary800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _StopRow extends StatelessWidget {
  const _StopRow({
    required this.title,
    required this.subtitle,
    required this.iconAsset,
    required this.showConnectorAbove,
    required this.showConnectorBelow,
  });

  final String title;
  final String subtitle;
  final String iconAsset;
  final bool showConnectorAbove;
  final bool showConnectorBelow;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 20,
          child: Column(
            children: [
              if (showConnectorAbove)
                const _DashedConnector(height: 4)
              else
                const SizedBox(height: 4),
              SvgPicture.asset(iconAsset, width: 20, height: 20),
              if (showConnectorBelow)
                const _DashedConnector(height: 28)
              else
                const SizedBox(height: 4),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 2, bottom: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  title,
                  textAlign: TextAlign.right,
                  style: AppTextStyles.arabicRegular12.copyWith(
                    color: AppColors.primary950,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  textAlign: TextAlign.right,
                  style: AppTextStyles.arabicRegular9.copyWith(
                    color: AppColors.gray400,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    required this.valueColor,
    this.labelColor = AppColors.primary950,
    this.isBoldValue = false,
  });

  final String label;
  final String value;
  final Color valueColor;
  final Color labelColor;
  final bool isBoldValue;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            textAlign: TextAlign.right,
            style: AppTextStyles.arabicRegular12.copyWith(color: labelColor),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          value,
          style:
              (isBoldValue
                      ? AppTextStyles.arabicBold12
                      : AppTextStyles.arabicRegular12)
                  .copyWith(color: valueColor),
        ),
      ],
    );
  }
}

class _DashedConnector extends StatelessWidget {
  const _DashedConnector({this.height = 24});

  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 20,
      height: height,
      child: const CustomPaint(painter: _DashedLinePainter()),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  const _DashedLinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary500
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    const dashHeight = 3.0;
    const gap = 2.0;
    var y = 0.0;

    while (y < size.height) {
      final endY = (y + dashHeight).clamp(0.0, size.height);
      canvas.drawLine(
        Offset(size.width / 2, y),
        Offset(size.width / 2, endY),
        paint,
      );
      y += dashHeight + gap;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
