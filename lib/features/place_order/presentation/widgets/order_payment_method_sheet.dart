import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/app_radio_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum OrderPaymentMethod { mtnCash, electronic, wallet, cash }

class CashCollectionPoint {
  const CashCollectionPoint({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.iconAsset,
  });

  final String id;
  final String title;
  final String subtitle;
  final String iconAsset;
}

class OrderPaymentMethodSheetResult {
  const OrderPaymentMethodSheetResult({
    required this.method,
    required this.label,
    this.cashPointId,
  });

  final OrderPaymentMethod method;
  final String label;
  final String? cashPointId;
}

class OrderPaymentMethodSheet extends StatefulWidget {
  const OrderPaymentMethodSheet({
    super.key,
    this.initialMethod = OrderPaymentMethod.mtnCash,
    this.initialCashPointId,
    this.walletBalanceLabel = '422.2 ل.س',
    this.cashPoints = defaultCashPoints,
  });

  static const defaultCashPoints = [
    CashCollectionPoint(
      id: 'pickup',
      title: 'البناء البديل، شارع الثورة، دمشق',
      subtitle: 'الطابق: 2، رقم الهاتف: 0999 999 999، الاسم: محمد',
      iconAsset: AppAssets.pointsPickUpIcon,
    ),
    CashCollectionPoint(
      id: 'mid',
      title: 'برج الاتصالات، دمشق',
      subtitle:
          'رقم الشقة: 12، الطابق: 5، معلم: مقابل الحديقة، رقم الهاتف: 0999 999 999، الاسم: أحمد',
      iconAsset: AppAssets.pointsMidStopIcon,
    ),
    CashCollectionPoint(
      id: 'dropoff',
      title: 'مدينة الشباب، كفرسوسة، دمشق',
      subtitle: 'رقم الهاتف: 0999 999 999',
      iconAsset: AppAssets.pointsDropOffIcon,
    ),
  ];

  final OrderPaymentMethod initialMethod;
  final String? initialCashPointId;
  final String walletBalanceLabel;
  final List<CashCollectionPoint> cashPoints;

  static Future<OrderPaymentMethodSheetResult?> show(
    BuildContext context, {
    OrderPaymentMethod initialMethod = OrderPaymentMethod.mtnCash,
    String? initialCashPointId,
    String walletBalanceLabel = '422.2 ل.س',
    List<CashCollectionPoint>? cashPoints,
  }) {
    return showModalBottomSheet<OrderPaymentMethodSheetResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.gray100,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (_) => OrderPaymentMethodSheet(
        initialMethod: initialMethod,
        initialCashPointId: initialCashPointId,
        walletBalanceLabel: walletBalanceLabel,
        cashPoints: cashPoints ?? defaultCashPoints,
      ),
    );
  }

  static String labelFor(OrderPaymentMethod method) {
    switch (method) {
      case OrderPaymentMethod.mtnCash:
        return 'كاش MTN';
      case OrderPaymentMethod.electronic:
        return 'الدفع الالكتروني';
      case OrderPaymentMethod.wallet:
        return 'المحفظة';
      case OrderPaymentMethod.cash:
        return 'الدفع النقدي';
    }
  }

  @override
  State<OrderPaymentMethodSheet> createState() =>
      _OrderPaymentMethodSheetState();
}

class _OrderPaymentMethodSheetState extends State<OrderPaymentMethodSheet> {
  late OrderPaymentMethod _selected;
  late String? _selectedCashPointId;
  late bool _cashExpanded;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialMethod;
    _cashExpanded = _selected == OrderPaymentMethod.cash;
    _selectedCashPointId =
        widget.initialCashPointId ??
        (widget.cashPoints.isNotEmpty ? widget.cashPoints[1].id : null);
  }

  void _selectMethod(OrderPaymentMethod method) {
    setState(() {
      _selected = method;
      _cashExpanded = method == OrderPaymentMethod.cash;
    });
  }

  void _confirm() {
    Navigator.of(context).pop(
      OrderPaymentMethodSheetResult(
        method: _selected,
        label: OrderPaymentMethodSheet.labelFor(_selected),
        cashPointId: _selected == OrderPaymentMethod.cash
            ? _selectedCashPointId
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'طريقة الدفع',
              textAlign: TextAlign.right,
              style: AppTextStyles.arabicBold22.copyWith(
                color: AppColors.gray950,
              ),
            ),
            const SizedBox(height: 16),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.62,
              ),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _PaymentMethodRow(
                      title: 'كاش MTN',
                      subtitle: 'لا تحتاج سوى لرقم هاتفك',
                      iconAsset: AppAssets.mtnIcon,
                      isSelected: _selected == OrderPaymentMethod.mtnCash,
                      onTap: () => _selectMethod(OrderPaymentMethod.mtnCash),
                    ),
                    const SizedBox(height: 12),
                    _PaymentMethodRow(
                      title: 'الدفع الالكتروني',
                      subtitle: 'بطاقة الائتمان أو الخصم الفوري',
                      iconAsset: AppAssets.cardIcon,
                      isSelected: _selected == OrderPaymentMethod.electronic,
                      onTap: () => _selectMethod(OrderPaymentMethod.electronic),
                    ),
                    const SizedBox(height: 12),
                    _PaymentMethodRow(
                      title: 'المحفظة',
                      subtitle: widget.walletBalanceLabel,
                      iconAsset: AppAssets.emptyWalletIcon,
                      isSelected: _selected == OrderPaymentMethod.wallet,
                      onTap: () => _selectMethod(OrderPaymentMethod.wallet),
                    ),
                    const SizedBox(height: 12),
                    _CashPaymentSection(
                      isExpanded: _cashExpanded,
                      isSelected: _selected == OrderPaymentMethod.cash,
                      points: widget.cashPoints,
                      selectedPointId: _selectedCashPointId,
                      onHeaderTap: () => _selectMethod(OrderPaymentMethod.cash),
                      onPointSelected: (id) {
                        setState(() {
                          _selected = OrderPaymentMethod.cash;
                          _cashExpanded = true;
                          _selectedCashPointId = id;
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            AppButton(
              text: 'تأكيد',
              type: AppButtonType.primary,
              size: AppButtonSize.large,
              isExpanded: true,
              textStyle: AppTextStyles.arabicBold18,
              onPressed: _confirm,
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentMethodRow extends StatelessWidget {
  const _PaymentMethodRow({
    required this.title,
    required this.subtitle,
    required this.iconAsset,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String iconAsset;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            SvgPicture.asset(iconAsset, width: 32, height: 32),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    title,
                    textAlign: TextAlign.right,
                    style: AppTextStyles.arabicBold16.copyWith(
                      color: AppColors.gray950,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    textAlign: TextAlign.right,
                    style: AppTextStyles.arabicRegular12.copyWith(
                      color: AppColors.gray400,
                    ),
                  ),
                ],
              ),
            ),
            AppRadioButton<bool>(
              value: true,
              groupValue: isSelected,
              hitExtent: 32,
              onChanged: (_) => onTap(),
            ),
          ],
        ),
      ),
    );
  }
}

class _CashPaymentSection extends StatelessWidget {
  const _CashPaymentSection({
    required this.isExpanded,
    required this.isSelected,
    required this.points,
    required this.selectedPointId,
    required this.onHeaderTap,
    required this.onPointSelected,
  });

  final bool isExpanded;
  final bool isSelected;
  final List<CashCollectionPoint> points;
  final String? selectedPointId;
  final VoidCallback onHeaderTap;
  final ValueChanged<String> onPointSelected;

  @override
  Widget build(BuildContext context) {
    final header = InkWell(
      onTap: onHeaderTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            SvgPicture.asset(AppAssets.handMoneyIcon, width: 32, height: 32),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'الدفع النقدي',
                    textAlign: TextAlign.right,
                    style: AppTextStyles.arabicBold16.copyWith(
                      color: AppColors.gray950,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'الدفع للسائق عند وصول الطلب',
                    textAlign: TextAlign.right,
                    style: AppTextStyles.arabicRegular12.copyWith(
                      color: AppColors.gray400,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 32,
              height: 32,
              child: Center(
                child: Icon(
                  isExpanded
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  color: AppColors.gray400,
                  size: 20,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (!isSelected) {
      return header;
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.gray100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary500),
      ),
      child: Column(
        children: [
          header,
          if (isExpanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 4, 0, 8),
              child: Column(
                children: [
                  for (var i = 0; i < points.length; i++)
                    _CashPointRow(
                      point: points[i],
                      isSelected: points[i].id == selectedPointId,
                      showConnectorAbove: i > 0,
                      showConnectorBelow: i < points.length - 1,
                      onTap: () => onPointSelected(points[i].id),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _CashPointRow extends StatelessWidget {
  const _CashPointRow({
    required this.point,
    required this.isSelected,
    required this.showConnectorAbove,
    required this.showConnectorBelow,
    required this.onTap,
  });

  final CashCollectionPoint point;
  final bool isSelected;
  final bool showConnectorAbove;
  final bool showConnectorBelow;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
        child: Row(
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
                  SvgPicture.asset(point.iconAsset, width: 20, height: 20),
                  if (showConnectorBelow)
                    const _DashedConnector(height: 20)
                  else
                    const SizedBox(height: 4),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      point.title,
                      textAlign: TextAlign.right,
                      style: AppTextStyles.arabicRegular12.copyWith(
                        color: AppColors.gray950,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      point.subtitle,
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
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: AppRadioButton<bool>(
                value: true,
                groupValue: isSelected,
                hitExtent: 28,
                onChanged: (_) => onTap(),
              ),
            ),
          ],
        ),
      ),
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
      child: CustomPaint(painter: const _DashedLinePainter()),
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
