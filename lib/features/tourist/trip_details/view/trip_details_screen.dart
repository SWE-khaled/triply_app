import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:triply/core/routing/app_routes.dart';
import '../../../../core/data/my_bookings_public.dart';
import '../../../../core/helper/price_format.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/theme/app_theme_dark.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../core/widgets/app_shimmer.dart';
import '../../../../core/widgets/sign_in_required_dialog.dart';
import '../../guides/view/guide_profile_screen.dart';
import 'package:triply/features/chat/widgets/message_guide_button.dart';
import '../../my_trips/widgets/booking_badges.dart';
import '../../trips/models/trip.dart';
import '../cubit/guide_phone_cubit.dart';
import '../cubit/guide_phone_state.dart';
import '../cubit/trip_details_cubit.dart';

import '../widgets/booking_bar.dart';
import '../widgets/details_header.dart';
import '../widgets/details_info.dart';
import '../widgets/details_tab_content.dart';
import '../widgets/details_tabs.dart';
import '../widgets/guide_card.dart';

class TripDetailsScreen extends StatelessWidget {
  final Trip trip;

  /// True when opened from My Trips (already booked): hides Book Now.
  final bool isBooked;

  const TripDetailsScreen({
    super.key,
    required this.trip,
    this.isBooked = false,
  });

  static const List<String> tabs = ['About', 'Highlight', 'Itinerary', 'Notes'];

  /// Booking summary shown when opened from My Trips (already booked).
  /// The Book button stays hidden via [isBooked] — no re-booking.
  Widget _buildBookingCard(BuildContext context, Trip trip) {
    final entry = MyBookingsPublic.entryFor(trip.id);
    if (entry == null) return const SizedBox.shrink();
    final isPrivate = entry.kind == 'private';
    final isPending = entry.status == MyBookingsPublic.statusPending;
    return Container(
      padding: const EdgeInsets.all(14),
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
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Your booking',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppThemeColors.resolve(
                    context,
                    light: AppColors.title,
                    dark: AppThemeDark.textPrimary,
                  ),
                ),
              ),
              const Spacer(),
              BookingKindIcon(isPrivate: isPrivate),
            ],
          ),
          const SizedBox(height: 10),
          _bookingRow(
            context,
            'People',
            '${entry.seats} ${entry.seats == 1 ? 'person' : 'people'}',
          ),
          const SizedBox(height: 6),
          _bookingRow(
            context,
            'Total paid',
            'EGP ${formatEgp(entry.totalPaid)}',
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(
                'Status',
                style: TextStyle(
                  fontSize: 13,
                  color: AppThemeColors.resolve(
                    context,
                    light: AppColors.subtitle,
                    dark: AppThemeDark.textSecondary,
                  ),
                ),
              ),
              const Spacer(),
              if (isPending)
                const PendingApprovalLabel()
              else
                Text(
                  entry.status,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppThemeColors.resolve(
                      context,
                      light: AppColors.title,
                      dark: AppThemeDark.textPrimary,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _bookingRow(BuildContext context, String label, String value) {
    return Row(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: AppThemeColors.resolve(
              context,
              light: AppColors.subtitle,
              dark: AppThemeDark.textSecondary,
            ),
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppThemeColors.resolve(
              context,
              light: AppColors.title,
              dark: AppThemeDark.textPrimary,
            ),
          ),
        ),
      ],
    );
  }

  void _openGuideProfile(BuildContext context, String guideId) {
    if (guideId.isEmpty) return;
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => GuideProfileScreen(guideId: guideId)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TripDetailsCubit, TripDetailsState>(
      listener: (context, state) {
        if (state is TripDetailsSuccess && state.details.guideId.isNotEmpty) {
          context.read<GuidePhoneCubit>().loadPhone(state.details.guideId);
        }
      },
      child: Scaffold(
        backgroundColor: AppThemeColors.resolve(
          context,
          light: AppColors.background,
          dark: AppThemeDark.backgroundPrimary,
        ),
        body: BlocBuilder<TripDetailsCubit, TripDetailsState>(
          builder: (context, state) {
            if (state is! TripDetailsSuccess) {
              return state is TripDetailsError
                  ? AppErrorView(
                      message: state.error,
                      onRetry: () =>
                          context.read<TripDetailsCubit>().loadTrip(trip),
                    )
                  : const _TripDetailsSkeleton();
            }
            final details = state.details;
            return SingleChildScrollView(
              child: Column(
                children: [
                  DetailsHeader(
                    imageUrl: details.imageUrl,
                    onBack: () => Navigator.of(context).pop(),
                  ),
                  Container(
                    width: double.infinity,
                    transform: Matrix4.translationValues(0, -24, 0),
                    decoration: BoxDecoration(
                      color: AppThemeColors.resolve(
                        context,
                        light: Colors.white,
                        dark: AppThemeDark.backgroundPrimary,
                      ),
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(24),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          DetailsInfo(details: details),
                          const SizedBox(height: 18),
                          DetailsTabs(
                            tabs: tabs,
                            selectedIndex: state.selectedTab,
                            onSelected: (i) =>
                                context.read<TripDetailsCubit>().selectTab(i),
                          ),
                          const SizedBox(height: 14),
                          DetailsTabContent(
                            details: details,
                            selectedTab: state.selectedTab,
                          ),
                          const SizedBox(height: 16),
                          BookingBar(
                            details: details,
                            showBookNow: !isBooked,
                             onBookNow: () async {
                               if (!await requireSignIn(context) || !context.mounted) return;
                               Navigator.of(context).push(AppRoutes.booking(trip));
                             },
                          ),
                          if (details.guideId.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            MessageGuideButton(
                              expanded: true,
                              guideId: details.guideId,
                              guideName: details.guideName,
                              guideAvatar: details.guideAvatarUrl,
                            ),
                          ],
                          const SizedBox(height: 14),
                          BlocBuilder<GuidePhoneCubit, GuidePhoneState>(
                            builder: (context, phoneState) {
                              final phone = phoneState is GuidePhoneSuccess
                                  ? phoneState.phone
                                  : null;
                              return GuideCard(
                                details: details,
                                guidePhone: phone,
                                onTap: details.guideId.isEmpty
                                    ? null
                                    : () => _openGuideProfile(
                                        context,
                                        details.guideId,
                                      ),
                              );
                            },
                          ),
                          if (isBooked) ...[
                            const SizedBox(height: 16),
                            _buildBookingCard(context, trip),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _TripDetailsSkeleton extends StatelessWidget {
  const _TripDetailsSkeleton();

  @override
  Widget build(BuildContext context) => AppShimmer(
    child: SingleChildScrollView(
      child: Column(
        children: [
          const ShimmerBox(
            width: double.infinity,
            height: 300,
            borderRadius: BorderRadius.zero,
          ),
          Transform.translate(
            offset: const Offset(0, -20),
            child: ShimmerCard(
              radius: 24,
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  ShimmerLine(width: 210, height: 22),
                  SizedBox(height: 10),
                  ShimmerLine(width: 150, height: 12),
                  SizedBox(height: 20),
                  ShimmerBox(
                    width: double.infinity,
                    height: 44,
                    borderRadius: BorderRadius.all(Radius.circular(14)),
                  ),
                  SizedBox(height: 18),
                  ShimmerBox(
                    width: double.infinity,
                    height: 42,
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                  SizedBox(height: 18),
                  ShimmerLine(width: 100, height: 16),
                  SizedBox(height: 10),
                  ShimmerLine(height: 12),
                  SizedBox(height: 8),
                  ShimmerLine(width: 260, height: 12),
                  SizedBox(height: 18),
                  ShimmerCard(
                    padding: EdgeInsets.all(14),
                    child: Row(
                      children: [
                        ShimmerCircle(size: 48),
                        SizedBox(width: 12),
                        Expanded(child: ShimmerLine(width: 160, height: 13)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
