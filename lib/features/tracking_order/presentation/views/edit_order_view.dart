import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/app_text_field.dart';
import 'package:al_tayer_customer_app/features/home/presentation/widgets/points_card.dart';
import 'package:al_tayer_customer_app/features/place_order/presentation/widgets/delivery_item_details_form.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class EditOrderView extends StatefulWidget {
  const EditOrderView({super.key});

  @override
  State<EditOrderView> createState() => _EditOrderViewState();
}

class _EditOrderViewState extends State<EditOrderView> {
  static const _maxNotesLength = 500;

  late final TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    _notesController = TextEditingController(
      text: 'لو سمحت في نقطة التعبئة الأولى اتصل بي',
    );
    _notesController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _onNotesChanged(String value) {
    if (value.length <= _maxNotesLength) return;
    _notesController.text = value.substring(0, _maxNotesLength);
    _notesController.selection = TextSelection.collapsed(
      offset: _maxNotesLength,
    );
  }

  void _saveChanges() {
    // Save API will be wired later.
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final notesLength = _notesController.text.length;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.gray100,
        appBar: AppBarTitleBack(
          title: 'تعديل الطلب',
          backgroundColor: AppColors.white,
          onBackPressed: () => context.pop(),
        ),
        body: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
                children: [
                  Text(
                    'المسار',
                    textAlign: TextAlign.right,
                    style: AppTextStyles.arabicBold22.copyWith(
                      color: AppColors.gray950,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Material(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: PointsCard(
                        state: PointsCardState.midpoint,
                        onAddStopPressed: () {
                          // Wired when add-stop flow is ready.
                        },
                        onRefuelPressed: () {
                          // Wired when refill flow is ready.
                        },
                        onPointPressed: (index, title) {
                          // Wired when edit-point flow is ready.
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'تفاصيل العناصر المراد إيصالها',
                    textAlign: TextAlign.right,
                    style: AppTextStyles.arabicBold22.copyWith(
                      color: AppColors.gray950,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // const DeliveryItemDetailsForm(
                  //   typesExpanded: false,
                  //   valueExpanded: true,
                  //   dimensionsExpanded: true,
                  //   weightExpanded: false,
                  //   handlingExpanded: false,
                  //   showChooseLargerVehicle: false,
                  // ),
                  const SizedBox(height: 20),
                  Text(
                    'ملاحظات السائق',
                    textAlign: TextAlign.right,
                    style: AppTextStyles.arabicBold22.copyWith(
                      color: AppColors.gray950,
                    ),
                  ),
                  const SizedBox(height: 8),
                  AppTextField(
                    controller: _notesController,
                    showLabel: false,
                    showSupportingText: true,
                    supportingText: '$notesLength/$_maxNotesLength',
                    supportingTextAlign: TextAlign.left,
                    hintText: 'هل لديك أي تعليمات خاصة؟',
                    minLines: 8,
                    maxLines: 10,
                    width: double.infinity,
                    onChanged: _onNotesChanged,
                  ),
                ],
              ),
            ),
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + bottomInset),
              child: AppButton(
                text: 'حفظ التغييرات',
                type: AppButtonType.primary,
                size: AppButtonSize.large,
                isExpanded: true,
                textStyle: AppTextStyles.arabicBold18,
                onPressed: _saveChanges,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
