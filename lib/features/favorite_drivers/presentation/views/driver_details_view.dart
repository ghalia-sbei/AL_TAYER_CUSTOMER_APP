import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_snackbar.dart';
import 'package:al_tayer_customer_app/core/widgets/custom_dialog.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/presentation/models/driver_details_args.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/presentation/view_models/driver_details/driver_details_cubit.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/presentation/view_models/driver_details/driver_details_state.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/presentation/widgets/driver_comment_card.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/presentation/widgets/driver_rating_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class DriverDetailsView extends StatefulWidget {
  const DriverDetailsView({super.key, required this.args});

  final DriverDetailsArgs args;

  @override
  State<DriverDetailsView> createState() => _DriverDetailsViewState();
}

class _DriverDetailsViewState extends State<DriverDetailsView> {
  @override
  void initState() {
    super.initState();
    context.read<DriverDetailsCubit>().load();
  }

  void _showRemoveFavoriteDialog() {
    CustomDialog.show(
      context: context,
      title: 'إزالة من المفضلة؟',
      subtitle: 'هل أنت متأكد من إزالة هذا السائق من قائمة المفضلة؟',
      primaryButtonText: 'نعم',
      secondaryButtonText: 'لا',
      onPrimaryPressed: () {
        context.read<DriverDetailsCubit>().removeFavorite();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.gray50,
        appBar: AppBarTitleIconBack(
          title: 'تفاصيل السائق',
          leadingAssetPath: AppAssets.locationCardTrashIcon,
          leadingColorize: false,
          backgroundColor: AppColors.gray50,
          onLeadingPressed: _showRemoveFavoriteDialog,
          onBackPressed: () => context.pop(),
        ),
        body: SafeArea(
          child: BlocConsumer<DriverDetailsCubit, DriverDetailsState>(
            listenWhen: (previous, current) =>
                previous.errorMessage != current.errorMessage ||
                previous.successMessage != current.successMessage ||
                previous.removed != current.removed,
            listener: (context, state) {
              if (state.removed) {
                context.pop(state.successMessage);
                return;
              }

              if (state.errorMessage != null) {
                AppSnackbar.show(
                  context,
                  text: state.errorMessage!,
                  type: AppSnackbarType.error,
                );
                context.read<DriverDetailsCubit>().clearMessages();
              }
            },
            builder: (context, state) {
              if (state.isLoading && state.details == null) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state.status == DriverDetailsStatus.failure &&
                  state.details == null) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(state.errorMessage ?? 'تعذر تحميل التفاصيل'),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: () =>
                            context.read<DriverDetailsCubit>().load(),
                        child: const Text('إعادة المحاولة'),
                      ),
                    ],
                  ),
                );
              }

              final details = state.details;
              if (details == null) {
                return const SizedBox.shrink();
              }

              final breakdown = details.ratingDistribution
                  .map(
                    (item) => DriverRatingBreakdown(
                      stars: item.stars,
                      percent: item.percentage,
                    ),
                  )
                  .toList();

              return Stack(
                children: [
                  ListView(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
                    children: [
                      DriverRatingContainer(
                        name: details.fullName.isNotEmpty
                            ? details.fullName
                            : (widget.args.name ?? ''),
                        imageUrl: details.avatarUrl,
                        licenseTag: '',
                        rating: details.averageRating,
                        maxRating: 5,
                        ordersCount: details.completedOrdersCount,
                        vehicleLabel: details.vehicleLabel,
                        breakdown: breakdown,
                      ),
                      const SizedBox(height: 12),
                      ...state.ratings.map(
                        (rating) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: DriverCommentCard(
                            userName: rating.reviewerName.isNotEmpty
                                ? rating.reviewerName
                                : 'مستخدم',
                            dateLabel: rating.dateLabel,
                            rating: rating.rating,
                            body: rating.comment,
                            imageUrl: rating.reviewerAvatarUrl,
                            tags: rating.tags,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (state.isRemoving)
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
}
