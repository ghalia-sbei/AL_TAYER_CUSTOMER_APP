import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/features/home/presentation/widgets/order_type_card.dart';
import 'package:flutter/material.dart';

class OrderTypeOption {
  const OrderTypeOption({
    required this.id,
    required this.title,
    required this.description,
    required this.priceLabel,
    this.showTag = false,
  });

  final String id;
  final String title;
  final String description;
  final String priceLabel;
  final bool showTag;
}

class OrderTypeSheetResult {
  const OrderTypeSheetResult({required this.selectedOptionId});

  final String selectedOptionId;
}

class OrderTypeSheet extends StatefulWidget {
  const OrderTypeSheet({super.key, this.initialSelectedId});

  final String? initialSelectedId;

  static const options = [
    OrderTypeOption(
      id: 'normal',
      title: 'عادي',
      description: 'الخيار الستاندرد، يصلح لجميع الطلبات!',
      priceLabel: '50,000 ل.س',
    ),
    OrderTypeOption(
      id: 'priority',
      title: 'أولوية',
      description: 'مطابقة أسرع للطلبات السريعة!',
      priceLabel: '85,000 ل.س',
      showTag: true,
    ),
  ];

  static Future<OrderTypeSheetResult?> show(
    BuildContext context, {
    String? initialSelectedId,
  }) {
    return showModalBottomSheet<OrderTypeSheetResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => OrderTypeSheet(initialSelectedId: initialSelectedId),
    );
  }

  @override
  State<OrderTypeSheet> createState() => _OrderTypeSheetState();
}

class _OrderTypeSheetState extends State<OrderTypeSheet> {
  late String _selectedId;

  @override
  void initState() {
    super.initState();
    _selectedId = widget.initialSelectedId ?? OrderTypeSheet.options.first.id;
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 5, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                  icon: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: AppColors.primary500,
                    size: 28,
                  ),
                ),
              ),
              Text(
                'نوع الطلب',
                textAlign: TextAlign.right,
                style: AppTextStyles.arabicBold22.copyWith(
                  color: AppColors.gray950,
                ),
              ),
              const SizedBox(height: 16),
              for (var i = 0; i < OrderTypeSheet.options.length; i++) ...[
                if (i > 0) const SizedBox(height: 10),
                OrderTypeCard(
                  title: OrderTypeSheet.options[i].title,
                  description: OrderTypeSheet.options[i].description,
                  priceLabel: OrderTypeSheet.options[i].priceLabel,
                  showTag: OrderTypeSheet.options[i].showTag,
                  state: _selectedId == OrderTypeSheet.options[i].id
                      ? OrderTypeCardState.selected
                      : OrderTypeCardState.defaultState,
                  onTap: () {
                    setState(() {
                      _selectedId = OrderTypeSheet.options[i].id;
                    });
                  },
                ),
              ],
              const SizedBox(height: 24),
              AppButton(
                text: 'كمّل',
                type: AppButtonType.primary,
                size: AppButtonSize.large,
                isExpanded: true,
                textStyle: AppTextStyles.arabicBold18,
                onPressed: () {
                  Navigator.of(
                    context,
                  ).pop(OrderTypeSheetResult(selectedOptionId: _selectedId));
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
