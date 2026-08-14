import 'package:al_tayer_customer_app/app/di/service_locator.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/features/home/presentation/widgets/order_type_card.dart';
import 'package:al_tayer_customer_app/features/place_order/presentation/view_models/place_order/place_order_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OrderTypeOption {
  const OrderTypeOption({
    required this.id,
    required this.title,
    required this.description,
    this.showTag = false,
  });

  final String id;
  final String title;
  final String description;
  final bool showTag;
}

class OrderTypeSheetResult {
  const OrderTypeSheetResult({required this.selectedOptionId});

  final String selectedOptionId;
}

class OrderTypeSheet extends StatefulWidget {
  const OrderTypeSheet({
    super.key,
    this.initialSelectedId,
  });

  final String? initialSelectedId;

  static const options = [
    OrderTypeOption(
      id: 'normal',
      title: 'عادي',
      description: 'الخيار الستاندرد، يصلح لجميع الطلبات!',
    ),
    OrderTypeOption(
      id: 'priority',
      title: 'أولوية',
      description: 'مطابقة أسرع للطلبات السريعة!',
      showTag: true,
    ),
  ];

  static const placeholderPrice = '--';

  static Future<OrderTypeSheetResult?> show(
    BuildContext context, {
    String? initialSelectedId,
  }) {
    return showModalBottomSheet<OrderTypeSheetResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      barrierColor: AppColors.transparent,
      builder: (_) => OrderTypeSheet(
        initialSelectedId: initialSelectedId,
      ),
    );
  }

  @override
  State<OrderTypeSheet> createState() => _OrderTypeSheetState();
}

class _OrderTypeSheetState extends State<OrderTypeSheet> {
  late String _selectedId;
  var _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _selectedId = widget.initialSelectedId ?? OrderTypeSheet.options.first.id;
  }

  void _setExpanded(bool value) {
    if (_isExpanded == value) return;
    setState(() => _isExpanded = value);
  }

  String _priceLabel(String? value) {
    if (value == null || value.trim().isEmpty) {
      return OrderTypeSheet.placeholderPrice;
    }
    return value;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlaceOrderCubit, PlaceOrderState>(
      bloc: getIt<PlaceOrderCubit>(),
      builder: (context, cubitState) {
        final normalPrice = _priceLabel(cubitState.normalEstimate?.subtotalLabel);
        final priorityPrice =
            _priceLabel(cubitState.priorityEstimate?.subtotalLabel);

        return SizedBox.expand(
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              if (_isExpanded)
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _setExpanded(false),
                    child: const ColoredBox(
                      color: Color(0x73000000),
                    ),
                  ),
                ),
              GestureDetector(
                onVerticalDragUpdate: (details) {
                  if (details.delta.dy < -6) _setExpanded(true);
                  if (details.delta.dy > 6) _setExpanded(false);
                },
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: Material(
                    color: AppColors.white,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                    child: SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Center(
                              child: GestureDetector(
                                onTap: () => _setExpanded(!_isExpanded),
                                child: Icon(
                                  _isExpanded
                                      ? Icons.keyboard_arrow_down_rounded
                                      : Icons.keyboard_arrow_up_rounded,
                                  color: AppColors.primary500,
                                  size: 28,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'نوع الطلب',
                              textAlign: TextAlign.right,
                              style: AppTextStyles.arabicBold22.copyWith(
                                color: AppColors.gray950,
                              ),
                            ),
                            const SizedBox(height: 12),
                            OrderTypeCard(
                              title: OrderTypeSheet.options[0].title,
                              description: OrderTypeSheet.options[0].description,
                              priceLabel: normalPrice,
                              showTag: OrderTypeSheet.options[0].showTag,
                              state: _selectedId == OrderTypeSheet.options[0].id
                                  ? OrderTypeCardState.selected
                                  : OrderTypeCardState.defaultState,
                              onTap: () => setState(
                                () => _selectedId = OrderTypeSheet.options[0].id,
                              ),
                            ),
                            if (_isExpanded) ...[
                              const SizedBox(height: 10),
                              OrderTypeCard(
                                title: OrderTypeSheet.options[1].title,
                                description:
                                    OrderTypeSheet.options[1].description,
                                priceLabel: priorityPrice,
                                showTag: OrderTypeSheet.options[1].showTag,
                                state:
                                    _selectedId == OrderTypeSheet.options[1].id
                                        ? OrderTypeCardState.selected
                                        : OrderTypeCardState.defaultState,
                                onTap: () => setState(
                                  () => _selectedId =
                                      OrderTypeSheet.options[1].id,
                                ),
                              ),
                            ],
                            const SizedBox(height: 20),
                            AppButton(
                              text: 'كمّل',
                              type: AppButtonType.primary,
                              size: AppButtonSize.large,
                              isExpanded: true,
                              textStyle: AppTextStyles.arabicBold18,
                              onPressed: () {
                                Navigator.of(context).pop(
                                  OrderTypeSheetResult(
                                    selectedOptionId: _selectedId,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
