import 'package:flutter/material.dart';
import '../../../../core/network/cached_image.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:triply/core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/theme/app_theme_dark.dart';
import '../../../common/auth/cubit/auth_cubit.dart'; // عدّل المسار لو مختلف

class MyStoryBubble extends StatelessWidget {
  final bool hasStory;
  final VoidCallback onAddTap;
  final VoidCallback onViewTap;

  const MyStoryBubble({
    super.key,
    required this.hasStory,
    required this.onAddTap,
    required this.onViewTap,
  });

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthCubit>().user;
    final photoUrl = user?.photoURL;
    final hasPhoto = photoUrl != null && photoUrl.isNotEmpty;

    return GestureDetector(
      onTap: hasStory ? onViewTap : onAddTap,
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                padding: const EdgeInsets.all(2.5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: hasStory
                        ? AppColors.accentOrange
                        : AppThemeColors.resolve(
                            context,
                            light: AppColors.cardBorder,
                            dark: AppThemeDark.borderDefault,
                          ),
                    width: hasStory ? 3 : 0,
                  ),
                ),
                child: CircleAvatar(
                  radius: 36,
                  backgroundColor: AppThemeColors.resolve(
                    context,
                    light: AppColors.chipGrey,
                    dark: AppThemeDark.surfaceElevated,
                  ),
                  backgroundImage: hasPhoto
                      ? cachedImageProvider(photoUrl)
                      : null,
                  onBackgroundImageError: hasPhoto ? (_, _) {} : null,
                  child: hasPhoto
                      ? null
                      : Icon(
                          Icons.person,
                          color: AppThemeColors.resolve(
                            context,
                            light: AppColors.textGrey,
                            dark: AppThemeDark.textSecondary,
                          ),
                          size: 28,
                        ),
                ),
              ),
              Positioned(
                bottom: -2,
                right: -2,
                child: GestureDetector(
                  onTap: onAddTap,
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: AppColors.primaryTeal,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppThemeColors.resolve(
                          context,
                          light: Colors.white,
                          dark: AppThemeDark.backgroundPrimary,
                        ),
                        width: 2,
                      ),
                    ),
                    child: const Icon(Icons.add, color: Colors.white, size: 14),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Your Story',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              letterSpacing: 0,
              color: AppThemeColors.resolve(
                context,
                light: AppColors.textDark,
                dark: AppThemeDark.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
