import 'dart:ui' as ui;

import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/services/device_location_service.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_snackbar.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/models/location_form_args.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/view_models/add_location/add_location_cubit.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/view_models/add_location/add_location_state.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/widgets/address_details_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:permission_handler/permission_handler.dart';

class AddLocationView extends StatefulWidget {
  const AddLocationView({super.key, this.args = const LocationFormArgs()});

  final LocationFormArgs args;

  @override
  State<AddLocationView> createState() => _AddLocationViewState();
}

class _AddLocationViewState extends State<AddLocationView> {
  static const _defaultTarget = LatLng(33.5138, 36.2765);
  static const _pinMarkerId = MarkerId('selected_location');
  static const _pinLogicalSize = 48.0;

  late final TextEditingController _searchController;
  late final TextEditingController _nameController;
  late final TextEditingController _floorController;
  late final TextEditingController _phoneController;
  late final TextEditingController _contactNameController;

  GoogleMapController? _mapController;
  BitmapDescriptor? _pinIcon;
  LatLng _pinPosition = _defaultTarget;
  var _ignoreNextCameraIdle = false;
  var _mapReady = false;
  var _isDraggingPin = false;
  var _sheetExpanded = false;
  var _saveAddress = false;

  @override
  void initState() {
    super.initState();
    final args = widget.args;
    _searchController = TextEditingController(
      text: args.formattedAddress ?? '',
    );
    _nameController = TextEditingController(text: args.name ?? '');
    _floorController = TextEditingController(text: args.floorBuilding ?? '');
    _phoneController = TextEditingController(text: args.phone ?? '');
    _contactNameController = TextEditingController(text: args.contactName ?? '');
    _saveAddress = args.saveAddress;
    if (args.latitude != null && args.longitude != null) {
      _pinPosition = LatLng(args.latitude!, args.longitude!);
    }
    _loadPinIcon();
  }

  @override
  void dispose() {
    _mapController?.dispose();
    _searchController.dispose();
    _nameController.dispose();
    _floorController.dispose();
    _phoneController.dispose();
    _contactNameController.dispose();
    super.dispose();
  }

  Future<void> _loadPinIcon() async {
    final pictureInfo = await vg.loadPicture(
      SvgAssetLoader(AppAssets.mapPointIcon),
      null,
    );
    try {
      final dpr =
          ui.PlatformDispatcher.instance.implicitView?.devicePixelRatio ?? 3.0;
      final width = (_pinLogicalSize * dpr).round();
      final height = (_pinLogicalSize * dpr).round();

      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.scale(width / pictureInfo.size.width);
      canvas.drawPicture(pictureInfo.picture);
      final image = await recorder.endRecording().toImage(width, height);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();

      if (!mounted || byteData == null) return;
      setState(() {
        _pinIcon = BitmapDescriptor.bytes(
          byteData.buffer.asUint8List(),
          imagePixelRatio: dpr,
        );
      });
    } finally {
      pictureInfo.picture.dispose();
    }
  }

  Set<Marker> get _markers => {
        Marker(
          markerId: _pinMarkerId,
          position: _pinPosition,
          icon: _pinIcon ?? BitmapDescriptor.defaultMarker,
          anchor: const Offset(0.5, 1),
          draggable: true,
          onDragStart: (_) {
            _isDraggingPin = true;
          },
          onDragEnd: (LatLng position) {
            _isDraggingPin = false;
            setState(() => _pinPosition = position);
            context.read<AddLocationCubit>().onPinMoved(
                  latitude: position.latitude,
                  longitude: position.longitude,
                );
          },
        ),
      };

  Future<void> _animateTo(LatLng target, {double zoom = 16}) async {
    final controller = _mapController;
    if (controller == null) return;

    _ignoreNextCameraIdle = true;
    setState(() => _pinPosition = target);
    await controller.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: target, zoom: zoom),
      ),
    );
  }

  Future<void> _goToMyLocation() async {
    final cubit = context.read<AddLocationCubit>();

    final permission = await Permission.locationWhenInUse.request();
    if (!permission.isGranted) {
      if (!mounted) return;
      AppSnackbar.show(
        context,
        text: 'يلزم السماح بالوصول للموقع لاستخدام موقعك الحالي',
        type: AppSnackbarType.warning,
      );
      return;
    }

    try {
      final target = await DeviceLocationService.getCurrentPosition();
      if (target == null) {
        if (!mounted) return;
        AppSnackbar.show(
          context,
          text: 'تعذر تحديد موقعك الحالي. تأكد أن خدمة الموقع مفعّلة.',
          type: AppSnackbarType.error,
        );
        return;
      }

      await _animateTo(target);
      await cubit.onPinMoved(
        latitude: target.latitude,
        longitude: target.longitude,
      );
    } catch (_) {
      if (!mounted) return;
      AppSnackbar.show(
        context,
        text: 'تعذر تحديد موقعك الحالي',
        type: AppSnackbarType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocConsumer<AddLocationCubit, AddLocationState>(
        listenWhen: (previous, current) =>
            previous.status != current.status ||
            previous.errorMessage != current.errorMessage ||
            previous.successMessage != current.successMessage ||
            previous.formattedAddress != current.formattedAddress ||
            previous.latitude != current.latitude ||
            previous.longitude != current.longitude,
        listener: (context, state) {
          if (state.formattedAddress != null &&
              _searchController.text != state.formattedAddress) {
            _searchController.text = state.formattedAddress!;
          }

          if (state.latitude != null &&
              state.longitude != null &&
              _mapReady &&
              !_isDraggingPin) {
            final next = LatLng(state.latitude!, state.longitude!);
            const epsilon = 0.00008;
            final movedFar =
                (next.latitude - _pinPosition.latitude).abs() > epsilon ||
                (next.longitude - _pinPosition.longitude).abs() > epsilon;
            if (movedFar) {
              _animateTo(next);
            }
          }

          if (state.errorMessage != null) {
            AppSnackbar.show(
              context,
              text: state.errorMessage!,
              type: AppSnackbarType.error,
            );
            context.read<AddLocationCubit>().clearMessages();
          } else if (state.status == AddLocationStatus.success) {
            AppSnackbar.show(
              context,
              text: state.successMessage ?? 'تم بنجاح',
              type: AppSnackbarType.success,
            );
            context.pop(true);
          }
        },
        builder: (context, state) {
          final cubit = context.read<AddLocationCubit>();
          final initialTarget =
              state.latitude != null && state.longitude != null
                  ? LatLng(state.latitude!, state.longitude!)
                  : _pinPosition;

          return Scaffold(
            backgroundColor: AppColors.gray100,
            body: Stack(
              children: [
                Positioned.fill(
                  child: GoogleMap(
                    initialCameraPosition: CameraPosition(
                      target: initialTarget,
                      zoom: 14,
                    ),
                    markers: _markers,
                    myLocationEnabled: true,
                    myLocationButtonEnabled: false,
                    zoomControlsEnabled: false,
                    mapToolbarEnabled: false,
                    compassEnabled: false,
                    onMapCreated: (controller) {
                      _mapController = controller;
                      _mapReady = true;
                      if (state.latitude != null && state.longitude != null) {
                        _animateTo(LatLng(state.latitude!, state.longitude!));
                      } else {
                        cubit.onPinMoved(
                          latitude: _defaultTarget.latitude,
                          longitude: _defaultTarget.longitude,
                        );
                      }
                    },
                    onCameraIdle: () {
                      if (_ignoreNextCameraIdle) {
                        _ignoreNextCameraIdle = false;
                      }
                    },
                    onTap: (LatLng position) {
                      cubit.hideSuggestions();
                      setState(() => _pinPosition = position);
                      cubit.onPinMoved(
                        latitude: position.latitude,
                        longitude: position.longitude,
                      );
                    },
                  ),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: AppBarSearchBack(
                    controller: _searchController,
                    hintText: 'ابحث عن عنوان...',
                    onBackPressed: () => context.pop(),
                    onSubmitted: cubit.submitSearch,
                  ),
                ),
                if (state.isResolvingLocation)
                  const Positioned(
                    top: 100,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Card(
                        child: Padding(
                          padding: EdgeInsets.all(10),
                          child: SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2.5),
                          ),
                        ),
                      ),
                    ),
                  ),
                if (state.showSuggestions && state.suggestions.isNotEmpty)
                  Positioned(
                    top: 100,
                    left: 16,
                    right: 16,
                    child: Material(
                      elevation: 4,
                      borderRadius: BorderRadius.circular(12),
                      color: AppColors.white,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 240),
                        child: ListView.separated(
                          shrinkWrap: true,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          itemCount: state.suggestions.length,
                          separatorBuilder: (_, _) => const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final suggestion = state.suggestions[index];
                            return ListTile(
                              title: Text(
                                suggestion.description,
                                textAlign: TextAlign.right,
                                style: AppTextStyles.arabicRegular14.copyWith(
                                  color: AppColors.gray950,
                                ),
                              ),
                              onTap: () {
                                _searchController.text = suggestion.description;
                                cubit.selectSuggestion(
                                  placeId: suggestion.placeId,
                                  description: suggestion.description,
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  right: 20,
                  bottom: _sheetExpanded ? 420 : 220,
                  child: _MyLocationButton(onPressed: _goToMyLocation),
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
                  child: AddressDetailsSheet(
                    nameController: _nameController,
                    floorController: _floorController,
                    phoneController: _phoneController,
                    contactNameController: _contactNameController,
                    isDefault: state.isDefault,
                    saveAddress: _saveAddress,
                    isExpanded: _sheetExpanded,
                    onExpandedChanged: (value) {
                      setState(() => _sheetExpanded = value);
                    },
                    onDefaultChanged: cubit.setDefault,
                    onSaveAddressChanged: (value) {
                      setState(() => _saveAddress = value);
                    },
                    isSubmitting: state.isSubmitting,
                    onSubmitPressed: state.isSubmitting
                        ? null
                        : () => cubit.submit(label: _nameController.text),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _MyLocationButton extends StatelessWidget {
  const _MyLocationButton({this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      shape: const CircleBorder(),
      elevation: 2,
      shadowColor: AppColors.gray950.withValues(alpha: 0.12),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox(
          width: 64,
          height: 64,
          child: Center(
            child: SvgPicture.asset(
              AppAssets.fabLocationIcon,
              width: 32,
              height: 32,
            ),
          ),
        ),
      ),
    );
  }
}
