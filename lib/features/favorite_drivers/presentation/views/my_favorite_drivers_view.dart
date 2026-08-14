import 'package:al_tayer_customer_app/app/router/route_names.dart';
import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/app_snackbar.dart';
import 'package:al_tayer_customer_app/core/widgets/empty_component.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/data/models/responses/favorite_driver_model.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/presentation/models/driver_details_args.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/presentation/view_models/my_favorite_drivers/my_favorite_drivers_cubit.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/presentation/view_models/my_favorite_drivers/my_favorite_drivers_state.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/presentation/widgets/add_favorite_driver_sheet.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/presentation/widgets/favorite_driver_card.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/presentation/widgets/filter_tag.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

class MyFavoriteDriversView extends StatefulWidget {
  const MyFavoriteDriversView({super.key});

  @override
  State<MyFavoriteDriversView> createState() => _MyFavoriteDriversViewState();
}

class _MyFavoriteDriversViewState extends State<MyFavoriteDriversView> {
  @override
  void initState() {
    super.initState();
    context.read<MyFavoriteDriversCubit>().loadDrivers();
  }

  Future<void> _onAddPressed() async {
    final phone = await AddFavoriteDriverSheet.show(context);
    if (phone == null || phone.isEmpty || !mounted) return;

    await context.read<MyFavoriteDriversCubit>().addDriverByPhone(
      countryCode: '+963',
      nationalNumber: phone,
    );
  }

  DriverAvailability _mapAvailability(FavoriteDriverModel driver) {
    return switch (driver.status?.trim().toLowerCase()) {
      'available' => DriverAvailability.available,
      'busy' => DriverAvailability.busy,
      _ => DriverAvailability.unavailable,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.gray100,
        appBar: AppBarTitleBack(
          title: 'السائقين المفضلين',
          onBackPressed: () => context.pop(),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
        body: SafeArea(
          child: BlocConsumer<MyFavoriteDriversCubit, MyFavoriteDriversState>(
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
                context.read<MyFavoriteDriversCubit>().clearMessages();
              } else if (state.successMessage != null) {
                AppSnackbar.show(
                  context,
                  text: state.successMessage!,
                  type: AppSnackbarType.success,
                );
                context.read<MyFavoriteDriversCubit>().clearMessages();
              }
            },
            builder: (context, state) {
              if (state.isLoading && state.drivers.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state.status == MyFavoriteDriversStatus.failure &&
                  state.drivers.isEmpty) {
                return Center(
                  child: EmptyComponent(
                    iconAsset: AppAssets.emptyDriversIcon,
                    text: 'تعذر تحميل السائقين',
                    text2: state.errorMessage ?? 'حاول مرة ثانية.',
                    button: true,
                    buttonText: 'إعادة المحاولة',
                    isButtonExpanded: false,
                    onButtonPressed: () =>
                        context.read<MyFavoriteDriversCubit>().loadDrivers(),
                  ),
                );
              }

              final isEmpty = state.isEmpty;
              return Stack(
                children: [
                  Positioned.fill(
                    child: isEmpty
                        ? _buildEmptyState()
                        : _buildDriversContent(state),
                  ),
                  if (!isEmpty)
                    Positioned(
                      left: 16,
                      bottom: 16,
                      child: _AddDriverFab(
                        onPressed: state.isAdding ? null : _onAddPressed,
                      ),
                    ),
                  if (state.isAdding)
                    const Positioned.fill(
                      child: ColoredBox(
                        color: Color(0x33000000),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildFilterEmptyState(String tag) {
    return Center(
      child: EmptyComponent(
        iconAsset: AppAssets.emptyDriversIcon,
        text: 'ما في سائقين لـ$tag',
        text2:
            'ما في سائقين مفضلين مطابقين لهالتصنيف حالياً. جرّب تصنيف تاني أو أضف سائق جديد.',
        button: false,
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

  Widget _buildDriversContent(MyFavoriteDriversState state) {
    final tags = state.filterTags;
    final drivers = state.filteredDrivers;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 20),
        SizedBox(
          height: 30,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            itemCount: tags.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              return FilterTag(
                text: tags[index],
                state: state.selectedTagIndex == index
                    ? FilterTagState.active
                    : FilterTagState.inactive,
                onTap: () =>
                    context.read<MyFavoriteDriversCubit>().selectTag(index),
              );
            },
          ),
        ),
        const SizedBox(height: 30),
        Expanded(
          child: drivers.isEmpty
              ? _buildFilterEmptyState(
                  tags[state.selectedTagIndex.clamp(0, tags.length - 1)],
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 96),
                  itemCount: drivers.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final driver = drivers[index];
                    return FavoriteDriverCard(
                      name: driver.fullName,
                      vehicleLabel: driver.vehicleLabel,
                      imageUrl: driver.avatarUrl,
                      availability: _mapAvailability(driver),
                      onTap: () async {
                        final result = await context.pushNamed<String>(
                          RouteNames.driverDetails,
                          extra: DriverDetailsArgs(
                            driverId: driver.driverId,
                            name: driver.fullName,
                          ),
                        );
                        if (!context.mounted || result == null) return;

                        context.read<MyFavoriteDriversCubit>().loadDrivers();
                        if (result.isNotEmpty) {
                          AppSnackbar.show(
                            context,
                            text: result,
                            type: AppSnackbarType.success,
                          );
                        }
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
