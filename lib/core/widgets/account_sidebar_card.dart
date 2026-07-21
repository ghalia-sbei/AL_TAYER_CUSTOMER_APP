import 'package:al_tayer_customer_app/app/di/service_locator.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/special_arrow_icon.dart';
import 'package:al_tayer_customer_app/core/widgets/user_avatar.dart';
import 'package:al_tayer_customer_app/features/auth/data/services/auth_session_service.dart';
import 'package:flutter/material.dart';

class AccountSidebarCard extends StatelessWidget {
  const AccountSidebarCard({
    super.key,
    this.onTap,
  });

  final VoidCallback? onTap;

  static const double _radius = 12;
  static const double _imageSize = 48;
  static const String _defaultName = 'مستخدم';
  static const String _roleLabel = 'مستخدم';

  @override
  Widget build(BuildContext context) {
    final authSession = getIt<AuthSessionService>();

    return ListenableBuilder(
      listenable: authSession,
      builder: (context, _) {
        final user = authSession.currentUser;
        final name = user?.fullName.isNotEmpty == true
            ? user!.fullName
            : _defaultName;

        return Directionality(
          textDirection: TextDirection.rtl,
          child: Material(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(_radius),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(_radius),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(
                  children: [
                    UserAvatar(
                      imageUrl: user?.avatar,
                      size: _imageSize,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            name,
                            textAlign: TextAlign.right,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.arabicBold14.copyWith(
                              color: AppColors.gray950,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.accent100,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              _roleLabel,
                              style: AppTextStyles.arabicRegular10.copyWith(
                                color: AppColors.accent500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    const SpecialArrowIcon(
                      color: AppColors.gray950,
                      size: 14,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
