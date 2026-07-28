import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/presentation/models/driver_details_args.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/presentation/widgets/driver_comment_card.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/presentation/widgets/driver_rating_container.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class DriverDetailsView extends StatelessWidget {
  const DriverDetailsView({super.key, required this.args});

  final DriverDetailsArgs args;

  static const _comments = [
    _CommentItem(
      userName: 'أحمد بلاليش',
      dateLabel: '19/5/2026',
      rating: 3.4,
      body: 'التواصل كان ممتاز قبل الوصول.',
    ),
    _CommentItem(userName: 'أحمد بلاليش', dateLabel: '19/5/2026', rating: 4.2),
    _CommentItem(
      userName: 'أحمد بلاليش',
      dateLabel: '19/5/2026',
      rating: 5,
      body: 'سائق محترم جداً ووصل بالوقت المحدد.',
    ),
  ];

  static const _breakdown = [
    DriverRatingBreakdown(stars: 5, percent: 10),
    DriverRatingBreakdown(stars: 4, percent: 60),
    DriverRatingBreakdown(stars: 3, percent: 25),
    DriverRatingBreakdown(stars: 2, percent: 10),
    DriverRatingBreakdown(stars: 1, percent: 5),
  ];

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.gray50,
        appBar: AppBarTitleIconBack(
          title: 'تفاصيل السائق',
          leadingAssetPath: AppBarIcons.support,
          leadingColorize: false,
          backgroundColor: AppColors.gray50,
          onLeadingPressed: () {},
          onBackPressed: () => context.pop(),
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
            children: [
              DriverRatingContainer(
                name: args.name,
                imageUrl: args.imageUrl,
                licenseTag: args.licenseTag,
                rating: args.rating,
                maxRating: args.maxRating,
                ordersCount: args.ordersCount,
                vehicleLabel: args.vehicleLabel,
                breakdown: _breakdown,
              ),
              const SizedBox(height: 12),
              ..._comments.map(
                (comment) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: DriverCommentCard(
                    userName: comment.userName,
                    dateLabel: comment.dateLabel,
                    rating: comment.rating,
                    body: comment.body,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CommentItem {
  const _CommentItem({
    required this.userName,
    required this.dateLabel,
    required this.rating,
    this.body,
  });

  final String userName;
  final String dateLabel;
  final double rating;
  final String? body;
}
