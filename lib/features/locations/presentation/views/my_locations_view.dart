import 'package:al_tayer_customer_app/app/router/route_names.dart';
import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/app_snackbar.dart';
import 'package:al_tayer_customer_app/core/widgets/custom_dialog.dart';
import 'package:al_tayer_customer_app/core/widgets/empty_component.dart';
import 'package:al_tayer_customer_app/features/locations/data/models/responses/saved_address_model.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/models/location_form_args.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/models/my_locations_args.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/models/selected_location_result.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/view_models/my_locations/my_locations_cubit.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/view_models/my_locations/my_locations_state.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/widgets/location_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class MyLocationsView extends StatefulWidget {
  const MyLocationsView({
    super.key,
    this.args = const MyLocationsArgs(),
  });

  final MyLocationsArgs args;

  @override
  State<MyLocationsView> createState() => _MyLocationsViewState();
}

class _MyLocationsViewState extends State<MyLocationsView> {
  bool get _selectForOrderStop => widget.args.selectForOrderStop;

  @override
  void initState() {
    super.initState();
    context.read<MyLocationsCubit>().loadAddresses();
  }

  Future<void> _openAddLocation() async {
    if (_selectForOrderStop) {
      final exit = await context.pushNamed<LocationMapExit>(
        RouteNames.addLocation,
        extra: const LocationFormArgs(
          isOrderStop: true,
          lockSearch: false,
        ),
      );
      if (exit?.confirmed != null && mounted) {
        context.pop(exit!.confirmed);
      }
      return;
    }

    final changed = await context.pushNamed<bool>(RouteNames.addLocation);
    if (changed == true && mounted) {
      context.read<MyLocationsCubit>().loadAddresses();
    }
  }

  Future<void> _openEditLocation(SavedAddressModel address) async {
    final changed = await context.pushNamed<bool>(
      RouteNames.addLocation,
      extra: LocationFormArgs(
        isEdit: true,
        id: address.id,
        name: address.label,
        formattedAddress: address.formattedAddress,
        latitude: address.latitude,
        longitude: address.longitude,
        governorateId: address.governorateId,
        isDefault: address.isDefault,
      ),
    );
    if (changed == true && mounted) {
      context.read<MyLocationsCubit>().loadAddresses();
    }
  }

  Future<void> _openSelectLocation(SavedAddressModel address) async {
    final exit = await context.pushNamed<LocationMapExit>(
      RouteNames.addLocation,
      extra: LocationFormArgs(
        isOrderStop: true,
        lockSearch: true,
        id: address.id,
        name: address.label,
        formattedAddress: address.formattedAddress,
        latitude: address.latitude,
        longitude: address.longitude,
        governorateId: address.governorateId,
        isDefault: address.isDefault,
        saveAddress: false,
      ),
    );
    if (exit?.confirmed != null && mounted) {
      context.pop(exit!.confirmed);
    }
  }

  void _showDeleteLocationDialog(SavedAddressModel address) {
    CustomDialog.show(
      context: context,
      title: 'متأكد بدك تحذفه؟',
      subtitle:
          'إذا حذفت هاد العنوان، رح يلغى من قائمة عناوينك المفضلة ورح تحتاج ترجع تحدده ع الخريطة يدوي بالطلبات الجاية.',
      primaryButtonText: 'خلّي العنوان',
      secondaryButtonText: 'حذف',
      secondaryButtonType: AppButtonType.secondary,
      secondaryForegroundColor: AppColors.error500,
      secondaryBorderColor: AppColors.error500,
      secondaryBackgroundColor: AppColors.white,
      textAlign: TextAlign.right,
      onPrimaryPressed: () {},
      onSecondaryPressed: () {
        context.read<MyLocationsCubit>().deleteAddress(address.id);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.gray100,
        appBar: AppBarTitleBack(
          title: 'عناويني',
          onBackPressed: () => context.pop(),
        ),
        body: SafeArea(
          child: BlocConsumer<MyLocationsCubit, MyLocationsState>(
            listenWhen: (previous, current) =>
                previous.errorMessage != current.errorMessage ||
                previous.successMessage != current.successMessage,
            listener: (context, state) {
              if (state.errorMessage != null) {
                AppSnackbar.show(
                  context,
                  text: state.errorMessage!,
                  type: AppSnackbarType.error,
                );
                context.read<MyLocationsCubit>().clearMessages();
              } else if (state.successMessage != null) {
                AppSnackbar.show(
                  context,
                  text: state.successMessage!,
                  type: AppSnackbarType.success,
                );
                context.read<MyLocationsCubit>().clearMessages();
              }
            },
            builder: (context, state) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                    child: LocationCard(
                      title: 'إضافة عنوان',
                      iconAsset: AppAssets.locationCardMapPointIcon,
                      arrowIconAsset: AppAssets.locationCardAddIcon,
                      showCaption: false,
                      showArrow: true,
                      showActions: false,
                      onTap: _openAddLocation,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(child: _buildBody(state)),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildBody(MyLocationsState state) {
    if (state.isLoading && state.addresses.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.isEmpty) {
      return const Center(
        child: EmptyComponent(
          iconAsset: AppAssets.emptyLocationsIcon,
          text: 'ما في عناوين',
          text2:
              'عناوينك المتكررة لسه مو موجودة هون. ضيف هلق الأماكن يلي بتشحن إلها دايماً لتسهّل وتسرّع طلباتك الجاية.',
          button: false,
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => context.read<MyLocationsCubit>().loadAddresses(),
      child: ListView.separated(
        clipBehavior: Clip.none,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        itemCount: state.addresses.length,
        separatorBuilder: (_, _) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          final address = state.addresses[index];
          final isActing = state.actingAddressId == address.id;
          return Opacity(
            opacity: isActing ? 0.55 : 1,
            child: LocationCard(
              title: address.displayTitle,
              subtitle: address.formattedAddress,
              state: address.isDefault
                  ? LocationCardState.defaultState
                  : LocationCardState.saved,
              showCaption: address.isDefault,
              showActions: !_selectForOrderStop,
              showArrow: _selectForOrderStop,
              onTap: _selectForOrderStop
                  ? () => _openSelectLocation(address)
                  : null,
              onArrowTap: _selectForOrderStop
                  ? () => _openSelectLocation(address)
                  : null,
              onEdit: _selectForOrderStop
                  ? null
                  : () => _openEditLocation(address),
              onDelete: _selectForOrderStop
                  ? null
                  : () => _showDeleteLocationDialog(address),
            ),
          );
        },
      ),
    );
  }
}
