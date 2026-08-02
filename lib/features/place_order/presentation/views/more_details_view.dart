import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_toggle.dart';
import 'package:al_tayer_customer_app/app/router/route_names.dart';
import 'package:al_tayer_customer_app/features/place_order/presentation/widgets/contact_number_sheet.dart';
import 'package:al_tayer_customer_app/features/place_order/presentation/widgets/custom_tile.dart';
import 'package:al_tayer_customer_app/features/place_order/presentation/widgets/order_payment_method_sheet.dart';
import 'package:al_tayer_customer_app/features/place_order/presentation/widgets/pricing_details_sheet.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MoreDetailsView extends StatefulWidget {
  const MoreDetailsView({super.key});

  @override
  State<MoreDetailsView> createState() => _MoreDetailsViewState();
}

class _MoreDetailsViewState extends State<MoreDetailsView> {
  var _sheetExpanded = false;
  var _preferFavoriteDrivers = false;
  var _contactNumber = '+963 934 153 153';
  var _paymentLabel = 'كاش MTN';
  var _paymentMethod = OrderPaymentMethod.mtnCash;
  String? _cashPointId;
  // TODO: replace with real wallet balance from wallet feature/API.
  final _walletBalance = 0.0;

  bool get _isWalletEmpty => _walletBalance <= 0;

  static const _lineItems = [
    PricingLineItem(label: 'قيمة التوصيل', amountLabel: '540 ل.س'),
    PricingLineItem(label: 'حقيبة حرارية', amountLabel: '100 ل.س'),
    PricingLineItem(label: 'محطة توقف إضافية', amountLabel: '50 ل.س'),
  ];

  String get _phoneDigits {
    final digits = _contactNumber.replaceAll(RegExp(r'[^\d]'), '');
    if (digits.startsWith('963') && digits.length > 3) {
      return digits.substring(3);
    }
    return digits;
  }

  Future<void> _openContactNumberSheet() async {
    final result = await ContactNumberSheet.show(
      context,
      initialPhone: _phoneDigits,
    );
    if (!mounted || result == null) return;
    setState(() => _contactNumber = result);
  }

  Future<void> _openPaymentMethodSheet() async {
    final result = await OrderPaymentMethodSheet.show(
      context,
      initialMethod: _paymentMethod,
      initialCashPointId: _cashPointId,
    );
    if (!mounted || result == null) return;
    setState(() {
      _paymentMethod = result.method;
      _paymentLabel = result.label;
      _cashPointId = result.cashPointId;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.gray100,
        appBar: AppBarTitleBack(
          title: 'المزيد من التفاصيل',
          backgroundColor: AppColors.white,
          onBackPressed: () => context.pop(),
        ),
        body: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 220),
              children: [
                CustomTile(
                  title: 'تفاصيل الأغراض المراد إيصالها',
                  subtitle: 'نوع العناصر - عدد الحزم - القيمة',
                  iconAsset: AppAssets.customTileBoxIcon,
                  onTap: () =>
                      context.pushNamed(RouteNames.deliveryItemDetails),
                ),
                const SizedBox(height: 10),
                CustomTile(
                  title: 'ملاحظات للسائق',
                  subtitle: 'اذا عندك اي تعليمات خاصة حطها هون',
                  iconAsset: AppAssets.customTileDocumentIcon,
                  onTap: () => context.pushNamed(RouteNames.driverNotes),
                ),
                const SizedBox(height: 10),
                CustomTile(
                  title: 'رقم التواصل',
                  subtitle: _contactNumber,
                  iconAsset: AppAssets.customTilePhoneIcon,
                  onTap: _openContactNumberSheet,
                ),
                const SizedBox(height: 10),
                CustomTile(
                  title: 'السائقين المفضلين أولاً',
                  iconAsset: AppAssets.customTilePersonsIcon,
                  trailing: CustomTileTrailing.toggle,
                  toggleState: _preferFavoriteDrivers
                      ? AppToggleState.active
                      : AppToggleState.inactive,
                  onToggleChanged: (value) {
                    setState(() => _preferFavoriteDrivers = value);
                  },
                ),
                const SizedBox(height: 10),
                CustomTile(
                  title: 'طريقة الدفع',
                  subtitle: _isWalletEmpty
                      ? '0 ل.س - اشحن المحفظة لتحصل على طلبات بشكل اسرع'
                      : _paymentLabel,
                  badgeLabel: _isWalletEmpty ? 'اشحن المحفظة' : null,
                  iconAsset: AppAssets.customTileMoneyIcon,
                  onTap: _openPaymentMethodSheet,
                ),
                const SizedBox(height: 10),
                CustomTile(
                  title: 'إضافة كوبون',
                  iconAsset: AppAssets.customTileTagIcon,
                  onTap: () async {
                    final code = await context.pushNamed<String>(
                      RouteNames.addCoupon,
                    );
                    if (!mounted || code == null) return;
                    // Selected coupon code available for order draft later.
                  },
                ),
              ],
            ),
            if (_sheetExpanded)
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _sheetExpanded = false),
                  child: const ColoredBox(color: Color(0x73000000)),
                ),
              ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: PricingDetailsSheet(
                totalLabel: '690 ل.س',
                lineItems: _lineItems,
                isExpanded: _sheetExpanded,
                onExpandedChanged: (value) {
                  setState(() => _sheetExpanded = value);
                },
                onReviewPressed: () {
                  context.pushNamed(RouteNames.reviewOrder);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
