import 'package:al_tayer_customer_app/app/di/service_locator.dart';
import 'package:al_tayer_customer_app/app/router/route_names.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/features/home/presentation/models/home_args.dart';
import 'package:al_tayer_customer_app/features/place_order/presentation/view_models/place_order/place_order_cubit.dart';
import 'package:al_tayer_customer_app/features/place_order/presentation/widgets/delivery_item_details_form.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class DeliveryItemDetailsView extends StatelessWidget {
  const DeliveryItemDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = getIt<PlaceOrderCubit>();

    return BlocBuilder<PlaceOrderCubit, PlaceOrderState>(
      bloc: cubit,
      builder: (context, state) {
        final vehicle = state.selectedVehicle;
        final dimensionsLabel = vehicle?.dimensionsLabel ?? '';

        return Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            backgroundColor: AppColors.gray100,
            appBar: AppBarTitleBack(
              title: 'معلومات الأغراض',
              backgroundColor: AppColors.white,
              onBackPressed: () => context.pop(),
            ),
            body: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
                DeliveryItemDetailsForm(
                  cargoCategories: state.cargoCategories,
                  handlingInstructions: state.handlingInstructions,
                  declaredValueBands: state.declaredValueBands,
                  weightBands: state.weightBands,
                  selectedCargoCategoryIds: state.selectedCargoCategoryIds,
                  selectedHandlingInstructionIds:
                      state.selectedHandlingInstructionIds,
                  selectedDeclaredValueBandId:
                      state.selectedDeclaredValueBandId,
                  selectedWeightBandId: state.selectedWeightBandId,
                  packageCount: state.packageCount,
                  shipmentImagePaths: state.shipmentImagePaths,
                  maxDimensionsLabel: dimensionsLabel,
                  onCargoCategoryToggled: cubit.toggleCargoCategory,
                  onHandlingInstructionToggled:
                      cubit.toggleHandlingInstruction,
                  onPackageCountChanged: cubit.setPackageCount,
                  onDeclaredValueBandSelected: cubit.setDeclaredValueBandId,
                  onWeightBandSelected: cubit.setWeightBandId,
                  onImageAdded: cubit.addShipmentImage,
                  onImageRemoved: cubit.removeShipmentImage,
                  onChooseLargerVehicle: () => context.goNamed(
                    RouteNames.home,
                    extra: const HomeArgs(
                      lockLocations: true,
                      lockSchedule: true,
                    ),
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
