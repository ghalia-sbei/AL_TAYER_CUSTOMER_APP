import 'package:al_tayer_customer_app/app/di/service_locator.dart';
import 'package:al_tayer_customer_app/app/router/route_names.dart';
import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/services/device_location_service.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_snackbar.dart';
import 'package:al_tayer_customer_app/features/locations/data/models/responses/saved_address_model.dart';
import 'package:al_tayer_customer_app/features/locations/data/repositories/locations_repository.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/models/location_form_args.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/models/select_location_args.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/models/selected_location_result.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/view_models/my_locations/my_locations_cubit.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/view_models/my_locations/my_locations_state.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/widgets/location_card.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/widgets/my_location_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:permission_handler/permission_handler.dart';

class SelectLocationView extends StatefulWidget {
  const SelectLocationView({
    super.key,
    this.args = const SelectLocationArgs(searchHint: 'نقطة التعبئة'),
  });

  final SelectLocationArgs args;

  @override
  State<SelectLocationView> createState() => _SelectLocationViewState();
}

class _SelectLocationViewState extends State<SelectLocationView> {
  final LocationsRepository _locationsRepository =
      getIt<LocationsRepository>();
  late final TextEditingController _searchController;

  var _locationServiceState = MyLocationCardState.disabled;
  String? _currentAddress;
  LatLng? _currentLatLng;
  int? _currentGovernorateId;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    context.read<MyLocationsCubit>().loadAddresses();
    _initLocationService();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _initLocationService() async {
    final status = await Permission.locationWhenInUse.status;
    if (!status.isGranted) return;
    await _loadCurrentLocation(openOnSuccess: false);
  }

  Future<void> _loadCurrentLocation({required bool openOnSuccess}) async {
    setState(() => _locationServiceState = MyLocationCardState.loading);

    final target = await DeviceLocationService.getCurrentPosition();
    if (!mounted) return;
    if (target == null) {
      setState(() => _locationServiceState = MyLocationCardState.disabled);
      AppSnackbar.show(
        context,
        text: 'تعذر تحديد موقعك الحالي. تأكد أن خدمة الموقع مفعّلة.',
        type: AppSnackbarType.error,
      );
      return;
    }

    final result = await _locationsRepository.reverseGeocode(
      latitude: target.latitude,
      longitude: target.longitude,
    );
    if (!mounted) return;

    result.fold(
      (_) {
        _currentLatLng = target;
        _currentAddress = null;
        _currentGovernorateId = null;
        setState(() => _locationServiceState = MyLocationCardState.enabled);
      },
      (place) {
        _currentLatLng = LatLng(
          place.latitude != 0 ? place.latitude : target.latitude,
          place.longitude != 0 ? place.longitude : target.longitude,
        );
        _currentAddress = place.formattedAddress;
        _currentGovernorateId = place.governorateId;
        setState(() => _locationServiceState = MyLocationCardState.enabled);
      },
    );

    if (openOnSuccess && mounted) {
      await _openCurrentLocation();
    }
  }

  Future<void> _openAddLocation(LocationFormArgs args) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final result = await context.pushNamed<SelectedLocationResult>(
      RouteNames.addLocation,
      extra: args,
    );
    if (result != null && mounted && widget.args.isOrderStop) {
      context.pop(result);
    }
  }

  Future<void> _openMyLocations() async {
    await context.pushNamed(RouteNames.myLocations);
    if (!mounted) return;
    context.read<MyLocationsCubit>().loadAddresses();
  }

  Future<void> _onLocationServiceTap() async {
    if (_locationServiceState == MyLocationCardState.loading) return;

    if (_locationServiceState == MyLocationCardState.disabled) {
      final status = await Permission.locationWhenInUse.request();
      if (!mounted) return;
      if (!status.isGranted) {
        AppSnackbar.show(
          context,
          text: 'يلزم السماح بالوصول للموقع لاستخدام موقعك الحالي',
          type: AppSnackbarType.warning,
        );
        return;
      }
      await _loadCurrentLocation(openOnSuccess: true);
      return;
    }

    await _openCurrentLocation();
  }

  Future<void> _openCurrentLocation() {
    final target = _currentLatLng;
    return _openAddLocation(
      LocationFormArgs(
        isOrderStop: widget.args.isOrderStop,
        formattedAddress: _currentAddress,
        latitude: target?.latitude,
        longitude: target?.longitude,
        governorateId: _currentGovernorateId,
      ),
    );
  }

  Future<void> _onSavedAddressTap(SavedAddressModel address) {
    return _openAddLocation(
      LocationFormArgs(
        isOrderStop: widget.args.isOrderStop,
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
  }

  void _onSearchSubmitted(String query) {
    final trimmed = query.trim();
    if (trimmed.length < 2) return;
    _openAddLocation(
      LocationFormArgs(
        isOrderStop: widget.args.isOrderStop,
        initialSearchQuery: trimmed,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.gray100,
        resizeToAvoidBottomInset: false,
        appBar: AppBarSearchBack(
          controller: _searchController,
          hintText: widget.args.searchHint,
          onBackPressed: () => context.pop(),
          onSubmitted: _onSearchSubmitted,
        ),
        body: SafeArea(
          child: BlocBuilder<MyLocationsCubit, MyLocationsState>(
            builder: (context, state) {
              return ListView(
                clipBehavior: Clip.none,
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                children: [
                  MyLocationCard(
                    state: _locationServiceState,
                    address: _currentAddress,
                    onTap: _onLocationServiceTap,
                  ),
                  const SizedBox(height: 12),
                  LocationCard(
                    title: 'عناويني',
                    iconAsset: AppAssets.locationCardLocationIcon,
                    showActions: false,
                    showArrow: true,
                    onTap: _openMyLocations,
                    onArrowTap: _openMyLocations,
                  ),
                  const SizedBox(height: 16),
                  if (state.isLoading && state.addresses.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else
                    for (final address in state.addresses) ...[
                      LocationCard(
                        title: address.displayTitle,
                        subtitle: address.formattedAddress,
                        iconAsset: AppAssets.locationCardBookmarkFilledIcon,
                        showCaption: address.isDefault,
                        showActions: false,
                        showArrow: true,
                        onTap: () => _onSavedAddressTap(address),
                      ),
                      const SizedBox(height: 16),
                    ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
