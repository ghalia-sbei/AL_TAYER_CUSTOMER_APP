import 'package:al_tayer_customer_app/app/di/service_locator.dart';
import 'package:al_tayer_customer_app/app/router/route_names.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/app_snackbar.dart';
import 'package:al_tayer_customer_app/core/widgets/app_text_field.dart';
import 'package:al_tayer_customer_app/features/home/presentation/widgets/additional_services_section.dart';
import 'package:al_tayer_customer_app/features/home/presentation/widgets/points_card.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/models/select_location_args.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/models/selected_location_result.dart';
import 'package:al_tayer_customer_app/features/place_order/data/models/vehicle_service_model.dart';
import 'package:al_tayer_customer_app/features/tracking_order/presentation/models/edit_order_args.dart';
import 'package:al_tayer_customer_app/features/tracking_order/presentation/view_models/edit_order/edit_order_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class EditOrderView extends StatefulWidget {
  const EditOrderView({super.key, required this.args});

  final EditOrderArgs args;

  @override
  State<EditOrderView> createState() => _EditOrderViewState();
}

class _EditOrderViewState extends State<EditOrderView> {
  static const _maxNotesLength = 500;

  late final EditOrderCubit _cubit;
  late final TextEditingController _notesController;
  var _notesHydrated = false;

  @override
  void initState() {
    super.initState();
    _cubit = getIt<EditOrderCubit>(param1: widget.args);
    _notesController = TextEditingController();
    _notesController.addListener(() {
      _cubit.setNotes(_notesController.text);
      setState(() {});
    });
    _cubit.load();
  }

  @override
  void dispose() {
    _notesController.dispose();
    _cubit.close();
    super.dispose();
  }

  void _onNotesChanged(String value) {
    if (value.length <= _maxNotesLength) return;
    _notesController.text = value.substring(0, _maxNotesLength);
    _notesController.selection = TextSelection.collapsed(
      offset: _maxNotesLength,
    );
  }

  Future<void> _onPointPressed(int index, String pointTitle) async {
    final stops = _cubit.state.stops;
    if (stops.isEmpty) return;

    final stopType = index == 0
        ? 'pickup'
        : index == stops.length - 1
            ? 'dropoff'
            : 'intermediate';

    final result = await context.pushNamed<SelectedLocationResult>(
      RouteNames.selectLocation,
      extra: SelectLocationArgs(
        searchHint: pointTitle,
        isOrderStop: true,
        stopType: stopType,
      ),
    );
    if (!mounted || result == null) return;

    _cubit.setStopAt(index: index, stop: result.toStop(stopType));
  }

  Future<void> _onAddStopPressed() async {
    if (_cubit.state.midStopCount >= EditOrderCubit.maxMidStops) {
      AppSnackbar.show(
        context,
        text: 'يمكنك إضافة 5 نقاط توقف كحد أقصى',
        type: AppSnackbarType.warning,
      );
      return;
    }

    final result = await context.pushNamed<SelectedLocationResult>(
      RouteNames.selectLocation,
      extra: const SelectLocationArgs(
        searchHint: 'نقطة توقف متوسطة',
        isOrderStop: true,
        stopType: 'intermediate',
      ),
    );
    if (!mounted || result == null) return;
    _cubit.addIntermediateStop(result.toStop('intermediate'));
  }

  List<VehicleAdditionalService> _mapServices(
    List<VehicleServiceModel> services,
  ) {
    return services.map((s) {
      if (s.isPerUnit && s.maxQuantity != null && s.maxQuantity! > 1) {
        final options = <VehicleServiceRadioOption>[];
        for (var q = s.minQuantity ?? 1; q <= s.maxQuantity!; q++) {
          final price = s.amount * q;
          final label = q == 1 ? s.name : '${s.name} × $q';
          options.add(
            VehicleServiceRadioOption(
              id: '${s.id}_$q',
              label: label,
              priceLabel: '${_formatAmount(price)} ل.س',
            ),
          );
        }
        return VehicleAdditionalService.expandableRadios(
          id: s.id.toString(),
          title: s.name,
          options: options,
        );
      }
      return VehicleAdditionalService.checkbox(
        id: s.id.toString(),
        title: s.name,
        trailingLabel: s.amountLabel,
      );
    }).toList();
  }

  static String _formatAmount(double value) {
    if (value == value.roundToDouble()) return value.toInt().toString();
    return value.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return BlocProvider.value(
      value: _cubit,
      child: BlocConsumer<EditOrderCubit, EditOrderState>(
        listenWhen: (prev, curr) =>
            prev.errorMessage != curr.errorMessage ||
            prev.successMessage != curr.successMessage ||
            prev.order?.id != curr.order?.id,
        listener: (context, state) {
          if (state.order != null && !_notesHydrated) {
            _notesHydrated = true;
            _notesController.text = state.notes;
          }
          if (state.errorMessage != null) {
            AppSnackbar.show(
              context,
              text: state.errorMessage!,
              type: AppSnackbarType.error,
            );
            _cubit.clearMessages();
          }
          if (state.successMessage != null) {
            AppSnackbar.show(
              context,
              text: state.successMessage!,
              type: AppSnackbarType.success,
            );
            _cubit.clearMessages();
            context.pop(true);
          }
        },
        builder: (context, state) {
          final notesLength = _notesController.text.length;
          final mappedServices = _mapServices(state.availableServices);
          final initialQuantities = {
            for (final e in state.selectedServiceQuantities.entries)
              e.key.toString(): e.value,
          };

          return Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              backgroundColor: AppColors.gray100,
              appBar: AppBarTitleBack(
                title: 'تعديل الطلب',
                backgroundColor: AppColors.white,
                onBackPressed: () => context.pop(),
              ),
              body: state.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : Column(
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
                                    midStopCount: state.midStopCount,
                                    pickupLabel: state.pickupLabel,
                                    dropoffLabel: state.dropoffLabel,
                                    midStopLabels: state.midStopLabels,
                                    onAddStopPressed: _onAddStopPressed,
                                    onMidStopRemoved: _cubit.removeIntermediateAt,
                                    onPointPressed: _onPointPressed,
                                    onRefuelPressed: () {
                                      // Refuel is not part of edit-order API.
                                    },
                                  ),
                                ),
                              ),
                              if (mappedServices.isNotEmpty) ...[
                                const SizedBox(height: 20),
                                Text(
                                  'الخدمات الإضافية',
                                  textAlign: TextAlign.right,
                                  style: AppTextStyles.arabicBold22.copyWith(
                                    color: AppColors.gray950,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                AdditionalServicesSection(
                                  key: ValueKey(
                                    'edit_services_${state.availableServices.length}_'
                                    '${state.selectedServiceQuantities.length}',
                                  ),
                                  services: mappedServices,
                                  initialQuantities: initialQuantities,
                                  onServiceToggled: (serviceId, quantity) {
                                    final id = int.tryParse(
                                      serviceId.split('_').first,
                                    );
                                    if (id == null) return;
                                    _cubit.toggleService(
                                      id,
                                      quantity: quantity,
                                    );
                                  },
                                ),
                              ],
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
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(24),
                            ),
                          ),
                          padding: EdgeInsets.fromLTRB(
                            16,
                            12,
                            16,
                            12 + bottomInset,
                          ),
                          child: AppButton(
                            text: state.isSaving
                                ? 'جاري الحفظ...'
                                : 'حفظ التغييرات',
                            type: AppButtonType.primary,
                            size: AppButtonSize.large,
                            isExpanded: true,
                            textStyle: AppTextStyles.arabicBold18,
                            onPressed:
                                state.isSaving ? null : () => _cubit.save(),
                          ),
                        ),
                      ],
                    ),
            ),
          );
        },
      ),
    );
  }
}
