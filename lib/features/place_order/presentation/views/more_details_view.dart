import 'package:al_tayer_customer_app/app/di/service_locator.dart';
import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_snackbar.dart';
import 'package:al_tayer_customer_app/core/widgets/app_toggle.dart';
import 'package:al_tayer_customer_app/app/router/route_names.dart';
import 'package:al_tayer_customer_app/features/place_order/presentation/view_models/place_order/place_order_cubit.dart';
import 'package:al_tayer_customer_app/features/place_order/presentation/widgets/contact_number_sheet.dart';
import 'package:al_tayer_customer_app/features/place_order/presentation/widgets/custom_tile.dart';
import 'package:al_tayer_customer_app/features/place_order/presentation/widgets/order_payment_method_sheet.dart';
import 'package:al_tayer_customer_app/features/place_order/presentation/widgets/pricing_details_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class MoreDetailsView extends StatefulWidget {
  const MoreDetailsView({super.key});

  @override
  State<MoreDetailsView> createState() => _MoreDetailsViewState();
}

class _MoreDetailsViewState extends State<MoreDetailsView> {
  var _sheetExpanded = false;

  PlaceOrderCubit get _cubit => getIt<PlaceOrderCubit>();

  @override
  void initState() {
    super.initState();
    _cubit.loadWalletBalance();
  }

  String _phoneDigits(String phone) {
    final digits = phone.replaceAll(RegExp(r'[^\d]'), '');
    if (digits.startsWith('963') && digits.length > 3) {
      return digits.substring(3);
    }
    return digits;
  }

  Future<void> _openContactNumberSheet(PlaceOrderState state) async {
    final result = await ContactNumberSheet.show(
      context,
      initialPhone: _phoneDigits(state.contactPhone),
    );
    if (!mounted || result == null) return;
    _cubit.setContactPhone(result);
  }

  Future<void> _openPaymentMethodSheet(PlaceOrderState state) async {
    final paymentMethod = switch (state.paymentMethod) {
      'wallet' => OrderPaymentMethod.wallet,
      'cash' => OrderPaymentMethod.cash,
      'mtn' => OrderPaymentMethod.mtnCash,
      'credit_card' => OrderPaymentMethod.electronic,
      _ => OrderPaymentMethod.mtnCash,
    };

    final walletBalance = state.walletBalance;
    final currency = state.walletCurrency == 'SYP' ? 'ل.س' : state.walletCurrency;
    final balanceLabel = '${_formatAmount(walletBalance)} $currency';

    final result = await OrderPaymentMethodSheet.show(
      context,
      initialMethod: paymentMethod,
      walletBalanceLabel: balanceLabel,
    );
    if (!mounted || result == null) return;

    final method = switch (result.method) {
      OrderPaymentMethod.wallet => 'wallet',
      OrderPaymentMethod.cash => 'cash',
      OrderPaymentMethod.mtnCash => 'mtn',
      OrderPaymentMethod.electronic => 'credit_card',
    };
    _cubit.setPaymentMethod(method);
    if (result.cashPointId != null) {
      final idx = int.tryParse(result.cashPointId!);
      _cubit.setCashCollectionStopIndex(idx);
    }
  }

  String _paymentLabel(PlaceOrderState state) {
    return switch (state.paymentMethod) {
      'wallet' => 'المحفظة',
      'cash' => 'الدفع النقدي',
      'mtn' => 'كاش MTN',
      'credit_card' => 'الدفع الالكتروني',
      _ => 'كاش MTN',
    };
  }

  static String _formatAmount(double value) {
    if (value == value.roundToDouble()) return value.toInt().toString();
    return value.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PlaceOrderCubit, PlaceOrderState>(
      bloc: _cubit,
      listenWhen: (prev, curr) =>
          prev.errorMessage != curr.errorMessage ||
          prev.successMessage != curr.successMessage,
      listener: (context, state) {
        if (state.errorMessage != null) {
          AppSnackbar.show(
            context,
            text: state.errorMessage!,
            type: AppSnackbarType.error,
          );
          _cubit.clearError();
        }
        if (state.successMessage != null) {
          AppSnackbar.show(
            context,
            text: state.successMessage!,
            type: AppSnackbarType.success,
          );
          _cubit.clearSuccess();
        }
      },
      builder: (context, state) {
        final estimate = state.activeEstimate;
        final lineItems = estimate?.items
                .map((e) => PricingLineItem(
                      label: e.label,
                      amountLabel: e.amountLabel,
                    ))
                .toList() ??
            [];

        final totalLabel = state.orderTotalLabel;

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
                      subtitle: state.driverNotes.isNotEmpty
                          ? state.driverNotes
                          : 'اذا عندك اي تعليمات خاصة حطها هون',
                      iconAsset: AppAssets.customTileDocumentIcon,
                      onTap: () async {
                        final note = await context
                            .pushNamed<String>(RouteNames.driverNotes);
                        if (!mounted || note == null) return;
                        _cubit.setDriverNotes(note);
                      },
                    ),
                    const SizedBox(height: 10),
                    CustomTile(
                      title: 'رقم التواصل',
                      subtitle: state.contactPhone.isNotEmpty
                          ? state.contactPhone
                          : 'أدخل رقم التواصل',
                      iconAsset: AppAssets.customTilePhoneIcon,
                      onTap: () => _openContactNumberSheet(state),
                    ),
                    const SizedBox(height: 10),
                    CustomTile(
                      title: 'السائقين المفضلين أولاً',
                      iconAsset: AppAssets.customTilePersonsIcon,
                      trailing: CustomTileTrailing.toggle,
                      toggleState:
                          state.assignmentStrategy == 'favorites_first'
                              ? AppToggleState.active
                              : AppToggleState.inactive,
                      onToggleChanged: (value) {
                        _cubit.setAssignmentStrategy(
                          value ? 'favorites_first' : 'standard',
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    CustomTile(
                      title: 'طريقة الدفع',
                      subtitle: _paymentLabel(state),
                      iconAsset: AppAssets.customTileMoneyIcon,
                      onTap: () => _openPaymentMethodSheet(state),
                    ),
                    const SizedBox(height: 10),
                    CustomTile(
                      title: 'إضافة كوبون',
                      subtitle: state.couponCode ?? '',
                      iconAsset: AppAssets.customTileTagIcon,
                      onTap: () async {
                        final code = await context
                            .pushNamed<String>(RouteNames.addCoupon);
                        if (!mounted || code == null || code.isEmpty) return;
                        _cubit.validateCoupon(code);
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
                    totalLabel: totalLabel,
                    lineItems: lineItems,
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
      },
    );
  }
}
