import 'package:flutter/material.dart';
import '../../../../core/network/cached_image.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_asset.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/theme/app_theme_dark.dart';
import '../../../../core/helper/price_format.dart';
import '../models/trip.dart';

class TripCard extends StatelessWidget {
  final Trip trip;
  final VoidCallback? onTap;
  final VoidCallback? onViewDetails;
  final VoidCallback? onChat;

  /// Currency label for the price (e.g. '\$' for private guide bookings).
  final String currencyLabel;

  const TripCard({
    super.key,
    required this.trip,
    this.onTap,
    this.onViewDetails,
    this.onChat,
    this.currencyLabel = 'EGP',
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppThemeColors.resolve(
            context,
            light: Colors.white,
            dark: AppThemeDark.surfaceDefault,
          ),
          border: Border.all(
            color: AppThemeColors.resolve(
              context,
              light: AppColors.cardBorder,
              dark: AppThemeDark.borderSubtle,
            ),
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        clipBehavior: Clip.antiAlias,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 105,
                height: 148,
                child: AppCachedImage(
                  trip.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    color: AppThemeColors.resolve(
                      context,
                      light: const Color(0xFFE6ECEF),
                      dark: AppThemeDark.backgroundTertiary,
                    ),
                    child: Icon(
                      Icons.image,
                      color: AppThemeColors.resolve(
                        context,
                        light: AppColors.subtitle,
                        dark: AppThemeDark.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  trip.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: AppThemeColors.resolve(
                                      context,
                                      light: AppColors.title,
                                      dark: AppThemeDark.textPrimary,
                                    ),
                                    height: 1.25,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on,
                                size: 13,
                                color: AppColors.pin,
                              ),
                              const SizedBox(width: 3),
                              Expanded(
                                child: Text(
                                  trip.dateLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: AppThemeColors.resolve(
                                      context,
                                      light: AppColors.dateText,
                                      dark: AppThemeDark.textSecondary,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          RichText(
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: 'Guide: ',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: AppThemeColors.resolve(
                                      context,
                                      light: AppColors.guideLabel,
                                      dark: AppThemeDark.textSecondary,
                                    ),
                                  ),
                                ),
                                TextSpan(
                                  text: trip.guideName,
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: AppThemeColors.resolve(
                                      context,
                                      light: AppColors.dateText,
                                      dark: AppThemeDark.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SvgPicture.asset(
                            AppAsset.iconPeople,
                            width: 14,
                            height: 14,
                            colorFilter: ColorFilter.mode(
                              AppThemeColors.resolve(
                                context,
                                light: const Color(0xFF526B72),
                                dark: AppThemeDark.textSecondary,
                              ),
                              BlendMode.srcIn,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${trip.maxPeople}',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppThemeColors.resolve(
                                    context,
                                    light: AppColors.dateText,
                                    dark: AppThemeDark.textSecondary,
                                  ),
                                  height: 1.2,
                                ),
                              ),
                              Text(
                                'People',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w400,
                                  color: AppThemeColors.resolve(
                                    context,
                                    light: AppColors.dateText,
                                    dark: AppThemeDark.textSecondary,
                                  ),
                                  height: 1.2,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  currencyLabel,
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppThemeColors.resolve(
                                      context,
                                      light: AppColors.price,
                                      dark: AppThemeDark.homeGuidePrice,
                                    ),
                                    height: 1.2,
                                  ),
                                ),
                                Text(
                                  formatEgp(trip.priceEgp),
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppThemeColors.resolve(
                                      context,
                                      light: AppColors.price,
                                      dark: AppThemeDark.homeGuidePrice,
                                    ),
                                    height: 1.15,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 4),
                          ElevatedButton(
                            onPressed: onViewDetails,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.accentOrange,
                              foregroundColor: Colors.white,
                              minimumSize: const Size(0, 28),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              elevation: 0,
                              textStyle: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            child: const Text('View Details'),
                          ),
                        ],
                      ),
                    ],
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
