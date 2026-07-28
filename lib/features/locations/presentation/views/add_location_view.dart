import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/models/location_form_args.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/widgets/address_details_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

class AddLocationView extends StatefulWidget {
  const AddLocationView({
    super.key,
    this.args = const LocationFormArgs(),
  });

  final LocationFormArgs args;

  @override
  State<AddLocationView> createState() => _AddLocationViewState();
}

class _AddLocationViewState extends State<AddLocationView> {
  final DraggableScrollableController _sheetController =
      DraggableScrollableController();
  late final TextEditingController _searchController;
  late final TextEditingController _nameController;
  late final TextEditingController _floorController;
  late final TextEditingController _phoneController;
  late final TextEditingController _contactController;

  var _isExpanded = false;
  late var _isDefault = widget.args.isDefault;

  bool get _isEditMode => widget.args.isEdit;

  @override
  void initState() {
    super.initState();
    final args = widget.args;
    _searchController = TextEditingController(
      text: args.searchAddress ??
          'سيينة فيلات شرقية، جانب حديقة زهور اللوتس',
    );
    _nameController = TextEditingController(text: args.name ?? '');
    _floorController = TextEditingController(text: args.floor ?? '');
    _phoneController = TextEditingController(text: args.phone ?? '');
    _contactController = TextEditingController(text: args.contactName ?? '');
    _sheetController.addListener(_onSheetSizeChanged);
  }

  @override
  void dispose() {
    _sheetController.removeListener(_onSheetSizeChanged);
    _sheetController.dispose();
    _searchController.dispose();
    _nameController.dispose();
    _floorController.dispose();
    _phoneController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  void _onSheetSizeChanged() {
    if (!_sheetController.isAttached) {
      return;
    }

    final shouldExpand =
        _sheetController.size >=
        (AddressDetailsSheet.collapsedSize + AddressDetailsSheet.expandedSize) /
            2;

    if (shouldExpand != _isExpanded) {
      setState(() => _isExpanded = shouldExpand);
    }
  }

  Future<void> _toggleSheet() async {
    final target = _isExpanded
        ? AddressDetailsSheet.collapsedSize
        : AddressDetailsSheet.expandedSize;

    await _sheetController.animateTo(
      target,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.gray100,
        appBar: AppBarSearchBack(
          controller: _searchController,
          hintText: 'ابحث عن عنوان...',
          onBackPressed: () => context.pop(),
        ),
        body: LayoutBuilder(
          builder: (context, constraints) {
            final fabBottom =
                constraints.maxHeight * AddressDetailsSheet.collapsedSize + 20;

            return Stack(
              children: [
                Positioned.fill(
                  child: ColoredBox(
                    color: AppColors.gray200,
                    child: Center(
                      child: Text(
                        'خريطة Google Maps\n(قريباً)',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.arabicRegular14.copyWith(
                          color: AppColors.gray500,
                        ),
                      ),
                    ),
                  ),
                ),
                if (_isExpanded)
                  Positioned.fill(
                    child: GestureDetector(
                      onTap: _toggleSheet,
                      child: ColoredBox(
                        color: AppColors.gray950.withValues(alpha: 0.35),
                      ),
                    ),
                  ),
                Positioned(
                  right: 20,
                  bottom: fabBottom,
                  child: _MyLocationButton(onPressed: () {}),
                ),
                DraggableScrollableSheet(
                  controller: _sheetController,
                  initialChildSize: AddressDetailsSheet.collapsedSize,
                  minChildSize: AddressDetailsSheet.collapsedSize,
                  maxChildSize: AddressDetailsSheet.expandedSize,
                  snap: true,
                  snapSizes: const [
                    AddressDetailsSheet.collapsedSize,
                    AddressDetailsSheet.expandedSize,
                  ],
                  builder: (context, scrollController) {
                    return AddressDetailsSheet(
                      scrollController: scrollController,
                      isExpanded: _isExpanded,
                      onToggleExpand: _toggleSheet,
                      nameController: _nameController,
                      floorController: _floorController,
                      phoneController: _phoneController,
                      contactController: _contactController,
                      isDefault: _isDefault,
                      isEditMode: _isEditMode,
                      onDefaultChanged: (value) {
                        setState(() => _isDefault = value);
                      },
                      onSubmitPressed: () {},
                    );
                  },
                ),
              ],
            );
          },
        ),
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
