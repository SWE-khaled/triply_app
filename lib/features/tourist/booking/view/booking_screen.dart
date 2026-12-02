import 'package:flutter/material.dart';
import '../../../../core/network/cached_image.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:triply/features/tourist/checkout/view/payment_view.dart';
import 'package:triply/core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/theme/app_theme_dark.dart';
import '../../../../core/widgets/circle_back_button.dart';
import '../../../../core/widgets/sign_in_required_dialog.dart';
import '../cubit/booking_cubit.dart';
import '../cubit/booking_state.dart';
import 'package:triply/features/tourist/booking/widgets/booking_widgets.dart';
import 'package:triply/features/tourist/guides/model/guide.dart';

class BookingScreen extends StatefulWidget {
  final Guide guide;

  const BookingScreen({super.key, required this.guide});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  late final BookingCubit _controller;
  late final TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    // Owned here (like the old controller) so every helper keeps working
    // unchanged; provided below for BlocBuilder rebuilds.
    _controller = BookingCubit(guide: widget.guide);
    _notesController = TextEditingController();
  }

  @override
  void dispose() {
    _controller.close();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _controller,
      child: BlocListener<BookingCubit, BookingState>(
        listener: (context, state) {
          final request = state.request;
          if (request is BookingRequestFailed) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(request.message)));
            return;
          }
          if (request is BookingRequestCreated) {
            final navigator = Navigator.of(context);
            final messenger = ScaffoldMessenger.of(context);
            navigator.push(
              MaterialPageRoute(
                builder: (_) => PaymentView(
                  price: _controller.total,
                  flow: PaymentFlow.privateBooking,
                  onPaymentSuccess: () => _controller.completePrivatePayment(),
                  onPaymentError: () => messenger.showSnackBar(
                    const SnackBar(
                      content: Text('The payment failed. Please try again.'),
                    ),
                  ),
                ),
              ),
            );
            return;
          }
          if (request is BookingRequestConfirmed) {
            AppRoutes.goToMyTrips(context);
          }
        },
        child: BlocBuilder<BookingCubit, BookingState>(
          builder: (context, _) {
            return Scaffold(
              backgroundColor: _resolveColor(
                Colors.white,
                AppThemeDark.backgroundPrimary,
              ),
              body: SafeArea(
                child: Builder(
                  builder: (context) {
                    if (_controller.stepIndex == 3) return _buildSuccess();
                    return Column(
                      children: [
                        _buildHeader(),
                        Expanded(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                            child: _buildStep(),
                          ),
                        ),
                        _buildBottomBar(),
                      ],
                    );
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ---------- Header ----------

  Widget _buildHeader() {
    final guide = _controller.guide;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _backButton(() {
                if (_controller.stepIndex == 0) {
                  Navigator.of(context).pop();
                } else {
                  _controller.back();
                }
              }),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Book Private Guide',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: _resolveColor(
                          const Color(0xFF0E5261),
                          AppThemeDark.homeSectionTitle,
                        ),
                      ),
                    ),
                    Text(
                      guide.name,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: _resolveColor(
                          AppColors.subtitle,
                          AppThemeDark.homeGuideSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          BookingStepper(stepIndex: _controller.stepIndex),
        ],
      ),
    );
  }

  Widget _backButton(VoidCallback onTap) {
    return CircleBackButton(
      icon: Icons.chevron_left,
      iconColor: _resolveColor(
        const Color(0xFF0E5261),
        AppThemeDark.iconPrimary,
      ),
      backgroundColor: _resolveColor(
        const Color(0xFFF3F4F6),
        AppThemeDark.surfaceDefault,
      ),
      onTap: onTap,
    );
  }

  Widget _buildStep() {
    switch (_controller.stepIndex) {
      case 0:
        return _buildDateTimeStep();
      case 1:
        return _buildDetailsStep();
      default:
        return _buildConfirmStep();
    }
  }

  // ---------- Step 1: Date & Time ----------

  Widget _buildDateTimeStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('SELECT PLACE'),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _resolveColor(
                AppColors.cardBorder,
                AppThemeDark.borderSubtle,
              ),
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _controller.selectedPlace?.id,
              hint: Text(
                'Choose a place to visit',
                style: TextStyle(
                  fontSize: 14,
                  color: _resolveColor(
                    AppColors.title,
                    AppThemeDark.textSecondary,
                  ),
                ),
              ),
              isExpanded: true,
              items: _controller.places
                  .map(
                    (p) => DropdownMenuItem(
                      value: p.id,
                      child: Text(
                        '${p.name} · ${p.city}',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          color: _resolveColor(
                            AppColors.title,
                            AppThemeDark.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (id) {
                if (id == null) return;
                _controller.setSelectedPlace(
                  _controller.places.firstWhere((p) => p.id == id),
                );
              },
            ),
          ),
        ),
        if (_controller.selectedPlace != null) ...[
          const SizedBox(height: 8),
          Text(
            'Guide rate: ${_controller.guide.formatPrice(_controller.guide.pricePerHour)}/hr · ${_controller.selectedPlace!.name}',
            style: TextStyle(
              fontSize: 12,
              color: _resolveColor(
                AppColors.subtitle,
                AppThemeDark.homeGuideSecondary,
              ),
            ),
          ),
        ],
        const SizedBox(height: 16),
        _sectionLabel('SELECT DATE'),
        const SizedBox(height: 8),
        InkWell(
          onTap: () async {
            final now = DateTime.now();
            final picked = await showDatePicker(
              context: context,
              initialDate: _controller.date ?? now,
              firstDate: now,
              lastDate: DateTime(now.year + 2),
            );
            if (picked != null) _controller.setDate(picked);
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _resolveColor(
                  AppColors.cardBorder,
                  AppThemeDark.borderSubtle,
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _controller.date == null ? '' : _controller.dateLabel,
                    style: TextStyle(
                      fontSize: 14,
                      color: _resolveColor(
                        AppColors.title,
                        AppThemeDark.textPrimary,
                      ),
                    ),
                  ),
                ),
                Icon(
                  Icons.calendar_today,
                  size: 18,
                  color: _resolveColor(
                    AppColors.hint,
                    AppThemeDark.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        _sectionLabel('SELECT TIME'),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            mainAxisExtent: 44,
          ),
          itemCount: BookingCubit.timeSlots.length,
          itemBuilder: (context, i) {
            final t = BookingCubit.timeSlots[i];
            return SelectableChip(
              label: t,
              selected: _controller.timeSlot == t,
              onSelected: _controller.setTimeSlot,
            );
          },
        ),
        const SizedBox(height: 16),
        _sectionLabel('DURATION'),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            mainAxisExtent: 44,
          ),
          itemCount: BookingCubit.durations.length,
          itemBuilder: (context, i) {
            final d = BookingCubit.durations[i];
            return SelectableChip(
              label: d,
              selected: _controller.durationLabel == d,
              onSelected: _controller.setDuration,
            );
          },
        ),
      ],
    );
  }

  // ---------- Step 2: Details ----------

  Widget _buildDetailsStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('NUMBER OF TRAVELERS'),
        const SizedBox(height: 8),
        Row(
          children: [
            _counterButton(Icons.remove, _controller.decrementTravelers),
            Expanded(
              child: Center(
                child: Text(
                  '${_controller.travelers}',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: _resolveColor(
                      AppColors.title,
                      AppThemeDark.homeGuideName,
                    ),
                  ),
                ),
              ),
            ),
            _counterButton(Icons.add, _controller.incrementTravelers),
          ],
        ),
        const SizedBox(height: 16),
        _sectionLabel('MEETING POINT'),
        const SizedBox(height: 8),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: BookingCubit.meetingPoints.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final m = BookingCubit.meetingPoints[i];
            return MeetingPointTile(
              label: m,
              selected: _controller.meetingPoint == m,
              onSelected: _controller.setMeetingPoint,
            );
          },
        ),
        const SizedBox(height: 16),
        _sectionLabel('NOTES (OPTIONAL)'),
        const SizedBox(height: 8),
        TextField(
          controller: _notesController,
          onChanged: _controller.setNotes,
          maxLines: 4,
          decoration: InputDecoration(
            hintText:
                'Any special requests, accessibility needs, or things we should know...',
            hintStyle: TextStyle(
              fontSize: 13,
              color: _resolveColor(AppColors.hint, AppThemeDark.textDisabled),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: _resolveColor(
                  AppColors.cardBorder,
                  AppThemeDark.borderSubtle,
                ),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: _resolveColor(
                  AppColors.cardBorder,
                  AppThemeDark.borderSubtle,
                ),
              ),
            ),
            contentPadding: const EdgeInsets.all(14),
          ),
        ),
      ],
    );
  }

  Widget _counterButton(IconData icon, VoidCallback onPressed) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: _resolveColor(
            AppColors.searchBg,
            AppThemeDark.surfaceElevated,
          ),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 18,
          color: _resolveColor(AppColors.primary, AppThemeDark.homeSeeAll),
        ),
      ),
    );
  }

  // ---------- Step 3: Confirm ----------

  Widget _buildConfirmStep() {
    final guide = _controller.guide;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: AppCachedImage(
                guide.avatarUrl,
                width: 48,
                height: 48,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  width: 48,
                  height: 48,
                  color: _resolveColor(
                    AppColors.primaryLight,
                    AppThemeDark.surfaceElevated,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    guide.name.isNotEmpty ? guide.name[0] : '?',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: _resolveColor(
                        AppColors.primary,
                        AppThemeDark.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  guide.name,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: _resolveColor(
                      AppColors.title,
                      AppThemeDark.homeGuideName,
                    ),
                  ),
                ),
                Text(
                  guide.specialty,
                  style: TextStyle(
                    fontSize: 12,
                    color: _resolveColor(
                      AppColors.subtitle,
                      AppThemeDark.homeGuideSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'Booking Summary',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: _resolveColor(
              AppColors.title,
              AppThemeDark.homeSectionTitle,
            ),
          ),
        ),
        const SizedBox(height: 6),
        SummaryRow(label: 'Date', value: _controller.dateLabel),
        SummaryRow(label: 'Time', value: _controller.timeSlot ?? ''),
        SummaryRow(label: 'Duration', value: _controller.durationLabel),
        SummaryRow(label: 'Travelers', value: _controller.travelersLabel),
        SummaryRow(label: 'Meeting Point', value: _controller.meetingPoint),
        const SizedBox(height: 12),
        Text(
          'Price Breakdown',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: _resolveColor(
              AppColors.title,
              AppThemeDark.homeSectionTitle,
            ),
          ),
        ),
        const SizedBox(height: 6),
        SummaryRow(
          label:
              '${guide.formatPrice(guide.pricePerHour)}/hr × ${_controller.durationHours} hrs × ${_controller.travelers} travelers',
          value: guide.formatPrice(_controller.subtotal),
        ),
        SummaryRow(
          label: 'Service fee (5%)',
          value: guide.formatPrice(_controller.serviceFee),
        ),
        Divider(
          color: _resolveColor(AppColors.cardBorder, AppThemeDark.borderSubtle),
        ),
        SummaryRow(
          label: 'Total',
          value: guide.formatPrice(_controller.total),
          bold: true,
        ),
        _paymentMethodCard(),
        const SizedBox(height: 12),
        _termsNote(),
      ],
    );
  }

  // ---------- Step 4: Success ----------

  Widget _buildSuccess() {
    final guide = _controller.guide;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: _resolveColor(
                AppColors.primaryLight,
                AppThemeDark.surfaceElevated,
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.check_circle,
              color: _resolveColor(AppColors.primary, AppThemeDark.homeSeeAll),
              size: 40,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Booking Confirmed!',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: _resolveColor(
                AppColors.primary,
                AppThemeDark.homeSectionTitle,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Your private tour with ${guide.name} is confirmed. A confirmation email has been sent to your inbox.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: _resolveColor(
                AppColors.subtitle,
                AppThemeDark.homeGuideSecondary,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: _resolveColor(
                  AppColors.cardBorder,
                  AppThemeDark.homeGuideBorder,
                ),
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: AppCachedImage(
                        guide.avatarUrl,
                        width: 44,
                        height: 44,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          width: 44,
                          height: 44,
                          color: _resolveColor(
                            AppColors.primaryLight,
                            AppThemeDark.surfaceElevated,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            guide.name.isNotEmpty ? guide.name[0] : '?',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: _resolveColor(
                                AppColors.primary,
                                AppThemeDark.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            guide.name,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: _resolveColor(
                                AppColors.title,
                                AppThemeDark.homeGuideName,
                              ),
                            ),
                          ),
                          Text(
                            guide.specialty,
                            style: TextStyle(
                              fontSize: 12,
                              color: _resolveColor(
                                AppColors.subtitle,
                                AppThemeDark.homeGuideSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _miniStat('Date', _controller.dateLabel)),
                    Expanded(
                      child: _miniStat('Duration', _controller.durationLabel),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _miniStat('Travelers', _controller.travelersLabel),
                    ),
                    Expanded(
                      child: _miniStat(
                        'Total',
                        guide.formatPrice(_controller.total),
                        highlight: true,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: _resolveColor(
                  AppColors.primary,
                  AppThemeDark.homeSeeAll,
                ),
                foregroundColor: _resolveColor(
                  Colors.white,
                  AppThemeDark.backgroundPrimary,
                ),
                minimumSize: const Size(0, 52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(26),
                ),
              ),
              child: const Text(
                'Back to Guide',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniStat(String label, String value, {bool highlight = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: _resolveColor(
              AppColors.subtitle,
              AppThemeDark.homeGuideSecondary,
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: highlight
                ? _resolveColor(AppColors.price, AppThemeDark.homeGuidePrice)
                : _resolveColor(AppColors.title, AppThemeDark.homeGuideName),
          ),
        ),
      ],
    );
  }

  // ---------- Bottom bar ----------

  Widget _buildBottomBar() {
    if (_controller.stepIndex == 0) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _controller.canContinueStep1 ? _controller.next : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: _resolveColor(
                  AppColors.primary,
                  AppThemeDark.homeSeeAll,
                ),
                foregroundColor: _resolveColor(
                  Colors.white,
                  AppThemeDark.backgroundPrimary,
                ),
                minimumSize: const Size(0, 52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(26),
                ),
              ),
              child: const Text(
                'Continue',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
      );
    }
    if (_controller.stepIndex == 1) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _controller.back,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26),
                    ),
                    side: BorderSide(
                      color: _resolveColor(
                        AppColors.cardBorder,
                        AppThemeDark.borderSubtle,
                      ),
                    ),
                  ),
                  child: Text(
                    'Back',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: _resolveColor(
                        AppColors.primary,
                        AppThemeDark.homeSeeAll,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: _controller.next,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _resolveColor(
                      AppColors.primary,
                      AppThemeDark.homeSeeAll,
                    ),
                    foregroundColor: _resolveColor(
                      Colors.white,
                      AppThemeDark.backgroundPrimary,
                    ),
                    minimumSize: const Size(0, 52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26),
                    ),
                  ),
                  child: const Text(
                    'Continue',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
    // Step 3 confirm
    final totalLabel = _controller.guide.formatPrice(_controller.total);
    final busy = _controller.request is BookingRequestLoading;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _controller.back,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26),
                  ),
                  side: BorderSide(
                    color: _resolveColor(
                      AppColors.cardBorder,
                      AppThemeDark.borderSubtle,
                    ),
                  ),
                ),
                child: Text(
                  'Back',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: _resolveColor(
                      AppColors.primary,
                      AppThemeDark.homeSeeAll,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                // Dispatches the booking write; the listener opens checkout.
                onPressed: busy ? null : _openCheckout,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _resolveColor(
                    AppColors.primary,
                    AppThemeDark.homeSeeAll,
                  ),
                  foregroundColor: _resolveColor(
                    Colors.white,
                    AppThemeDark.backgroundPrimary,
                  ),
                  minimumSize: const Size(0, 52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26),
                  ),
                ),
                child: Text(
                  'Confirm & Pay $totalLabel',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _paymentMethodCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _resolveColor(
            AppColors.cardBorder,
            AppThemeDark.homeGuideBorder,
          ),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.credit_card,
            color: _resolveColor(AppColors.primary, AppThemeDark.homeSeeAll),
            size: 26,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Payment Method',
                  style: TextStyle(
                    fontSize: 12,
                    color: _resolveColor(
                      AppColors.subtitle,
                      AppThemeDark.homeGuideSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Credit / Debit Card',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: _resolveColor(
                      AppColors.title,
                      AppThemeDark.homeGuideName,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Card details are entered securely in the next step.',
                  style: TextStyle(
                    fontSize: 12,
                    color: _resolveColor(
                      AppColors.subtitle,
                      AppThemeDark.homeGuideSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _termsNote() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.verified_user_outlined,
          size: 18,
          color: _resolveColor(AppColors.primary, AppThemeDark.homeSeeAll),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            'Secure payment. Free cancellation up to 48 hours before the tour. By confirming you agree to the Terms & Cancellation Policy.',
            style: TextStyle(
              fontSize: 12,
              color: _resolveColor(
                AppColors.subtitle,
                AppThemeDark.homeGuideSecondary,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// UI-only: the write, validation and payment orchestration live in
  /// [BookingCubit]; this just dispatches the action.
  Future<void> _openCheckout() async {
    if (!await requireSignIn(context) || !mounted) return;
    _controller.startPrivateBooking();
  }

  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: _resolveColor(
          AppColors.subtitle,
          AppThemeDark.homeGuideSecondary,
        ),
        letterSpacing: 0.5,
      ),
    );
  }

  Color _resolveColor(Color light, Color dark) =>
      AppThemeColors.resolve(context, light: light, dark: dark);
}
