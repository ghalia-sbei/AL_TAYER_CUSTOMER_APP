import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/empty_component.dart';
import 'package:al_tayer_customer_app/app/router/route_names.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/presentation/models/driver_details_args.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/presentation/widgets/add_favorite_driver_sheet.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/presentation/widgets/favorite_driver_card.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/presentation/widgets/filter_tag.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

class MyFavoriteDriversView extends StatefulWidget {
  const MyFavoriteDriversView({super.key});

  @override
  State<MyFavoriteDriversView> createState() => _MyFavoriteDriversViewState();
}

class _MyFavoriteDriversViewState extends State<MyFavoriteDriversView> {
  /// Toggle to preview the empty drivers state.
  static const bool _showEmptyDrivers = false;

  static const _tags = ['الكل', 'سيارة', 'موتور', 'فان', 'شاحنة'];

  var _selectedTagIndex = 0;

  final _drivers = const [
    _FavoriteDriverItem(
      name: 'أحمد الهلالي',
      vehicleLabel: 'سائق فان سبعة أقدام',
      vehicleTag: 'فان',
      availability: DriverAvailability.available,
    ),
    _FavoriteDriverItem(
      name: 'أحمد الهلالي',
      vehicleLabel: 'سائق فان سبعة أقدام',
      vehicleTag: 'فان',
      availability: DriverAvailability.unavailable,
    ),
    _FavoriteDriverItem(
      name: 'أحمد الهلالي',
      vehicleLabel: 'سائق فان سبعة أقدام',
      vehicleTag: 'فان',
      availability: DriverAvailability.busy,
    ),
    _FavoriteDriverItem(
      name: 'أحمد الهلالي',
      vehicleLabel: 'سائق فان سبعة أقدام',
      vehicleTag: 'فان',
      availability: DriverAvailability.available,
    ),
  ];

  List<_FavoriteDriverItem> get _allDrivers =>
      _showEmptyDrivers ? const [] : _drivers;

  List<_FavoriteDriverItem> get _filteredDrivers {
    if (_selectedTagIndex == 0) return _allDrivers;
    final tag = _tags[_selectedTagIndex];
    return _allDrivers.where((driver) => driver.vehicleTag == tag).toList();
  }

  bool get _isEmpty => _allDrivers.isEmpty;

  Future<void> _onAddPressed() async {
    await AddFavoriteDriverSheet.show(context);
  }

  @override
  Widget build(BuildContext context) {
    final drivers = _filteredDrivers;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.gray100,
        appBar: AppBarTitleBack(
          title: 'السائقين المفضلين',
          onBackPressed: () => context.pop(),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
        floatingActionButton: _isEmpty
            ? null
            : _AddDriverFab(onPressed: _onAddPressed),
        body: SafeArea(
          child: _isEmpty ? _buildEmptyState() : _buildDriversContent(drivers),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: EmptyComponent(
        iconAsset: AppAssets.emptyDriversIcon,
        text: 'ما في سائقين مفضلين حالياً',
        text2:
            'كل شيء جاهز! رح يبينوا السائقين اللي ضفتهم للمفضلة هون أول ما تضيف أول سائق.',
        button: true,
        buttonText: 'إضافة سائق',
        showButtonIcon: true,
        buttonIcon: Text(
          '+',
          style: AppTextStyles.arabicBold16.copyWith(color: AppColors.white),
        ),
        buttonIconPosition: AppButtonIconPosition.left,
        isButtonExpanded: false,
        onButtonPressed: _onAddPressed,
      ),
    );
  }

  Widget _buildDriversContent(List<_FavoriteDriverItem> drivers) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 20),
        SizedBox(
          height: 30,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            itemCount: _tags.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              return FilterTag(
                text: _tags[index],
                state: _selectedTagIndex == index
                    ? FilterTagState.active
                    : FilterTagState.inactive,
                onTap: () => setState(() => _selectedTagIndex = index),
              );
            },
          ),
        ),
        const SizedBox(height: 30),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 96),
            itemCount: drivers.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final driver = drivers[index];
              return FavoriteDriverCard(
                name: driver.name,
                vehicleLabel: driver.vehicleLabel,
                availability: driver.availability,
                onTap: () {
                  context.pushNamed(
                    RouteNames.driverDetails,
                    extra: DriverDetailsArgs(name: driver.name),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _AddDriverFab extends StatelessWidget {
  const _AddDriverFab({this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      shape: const CircleBorder(
        side: BorderSide(color: AppColors.gray200, width: 1),
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox(
          width: 56,
          height: 56,
          child: Center(
            child: SvgPicture.asset(
              AppAssets.fabAddIcon,
              width: 32,
              height: 32,
            ),
          ),
        ),
      ),
    );
  }
}

class _FavoriteDriverItem {
  const _FavoriteDriverItem({
    required this.name,
    required this.vehicleLabel,
    required this.vehicleTag,
    required this.availability,
  });

  final String name;
  final String vehicleLabel;
  final String vehicleTag;
  final DriverAvailability availability;
}
