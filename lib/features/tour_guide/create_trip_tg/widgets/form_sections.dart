import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl_phone_field/countries.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import '../../../../core/constants/egypt_cities.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/theme/app_theme_dark.dart';
import '../../../../core/utils/phone_validation.dart';
import 'guide_form_field.dart';

/// Static form sections. Controllers stay in the screen State;
/// sections are pure layout over the shared field widgets.
class BasicsSection extends StatelessWidget {
  final TextEditingController nameCtrl;
  final TextEditingController aboutCtrl;
  final TextEditingController locationCtrl;
  final TextEditingController labelCtrl;
  final TextEditingController phoneCtrl;
  final Country selectedCountry;
  final ValueChanged<Country> onPhoneCountryChanged;

  const BasicsSection({
    super.key,
    required this.nameCtrl,
    required this.aboutCtrl,
    required this.locationCtrl,
    required this.labelCtrl,
    required this.phoneCtrl,
    required this.selectedCountry,
    required this.onPhoneCountryChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const GuideFormLabel(text: 'Trip Name'),
        const SizedBox(height: 6),
        GuideFormField(
          controller: nameCtrl,
          hint: 'Enter the public trip title',
        ),
        const SizedBox(height: 12),
        const GuideFormLabel(text: 'About this trip'),
        const SizedBox(height: 6),
        GuideFormField(
          controller: aboutCtrl,
          hint: 'Describe the experience exactly as tourists will see it',
          maxLines: 4,
        ),
        const SizedBox(height: 12),
        GuideTwoCol(
          leftLabel: 'Location',
          leftField: DropdownSearch<String>(
            items: (filter, loadProps) => EgyptCities.tripEgyptLocations,
            selectedItem:
                EgyptCities.tripEgyptLocations.contains(locationCtrl.text)
                ? locationCtrl.text
                : null,
            popupProps: PopupProps.menu(
              showSearchBox: true,
              fit: FlexFit.loose,
              constraints: const BoxConstraints(maxHeight: 300),
              menuProps: MenuProps(
                backgroundColor: AppThemeColors.resolve(
                  context,
                  light: Colors.white,
                  dark: AppThemeDark.surfaceDefault,
                ),
                surfaceTintColor: Colors.transparent,
                borderRadius: BorderRadius.circular(14),
                elevation: 4,
              ),
              searchFieldProps: TextFieldProps(
                decoration: InputDecoration(
                  hintText: 'Search city',
                  hintStyle: TextStyle(
                    fontSize: 13,
                    color: AppThemeColors.resolve(
                      context,
                      light: const Color(0xFFB8B2A5),
                      dark: AppThemeDark.textDisabled,
                    ),
                  ),
                  prefixIcon: const Icon(Icons.search, size: 20),
                  filled: true,
                  fillColor: AppThemeColors.resolve(
                    context,
                    light: const Color(0xFFFBF6EA),
                    dark: AppThemeDark.surfaceElevated,
                  ),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            decoratorProps: DropDownDecoratorProps(
              baseStyle: const TextStyle(fontSize: 13),
              decoration: InputDecoration(
                hintText: 'Select city',
                hintStyle: TextStyle(
                  fontSize: 13,
                  color: AppThemeColors.resolve(
                    context,
                    light: const Color(0xFFB8B2A5),
                    dark: AppThemeDark.textDisabled,
                  ),
                ),
                filled: true,
                fillColor: AppThemeColors.resolve(
                  context,
                  light: const Color(0xFFFBF6EA),
                  dark: AppThemeDark.surfaceElevated,
                ),
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            onChanged: (value) => locationCtrl.text = value ?? '',
          ),
          rightLabel: 'Experience Label',
          rightField: GuideFormField(
            controller: labelCtrl,
            hint: 'Guided Tour',
          ),
        ),
        const SizedBox(height: 12),
        const GuideFormLabel(text: 'Enter Your Number'),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: AppThemeColors.resolve(
              context,
              light: const Color(0xFFFBF6EC),
              dark: AppThemeDark.surfaceElevated,
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: IntlPhoneField(
            controller: phoneCtrl,
            initialCountryCode: selectedCountry.code,
            countries: phoneCountries,
            keyboardType: TextInputType.phone,
            showCountryFlag: true,
            showDropdownIcon: true,
            disableLengthCheck: true,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: AppThemeColors.resolve(
                context,
                light: AppColors.textDark,
                dark: AppThemeDark.textPrimary,
              ),
            ),
            dropdownTextStyle: GoogleFonts.poppins(
              fontSize: 13,
              color: AppThemeColors.resolve(
                context,
                light: AppColors.textDark,
                dark: AppThemeDark.textPrimary,
              ),
            ),
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(phoneMaxLength(selectedCountry)),
            ],
            decoration: InputDecoration(
              hintText: phoneHintFor(selectedCountry),
              hintStyle: GoogleFonts.poppins(
                fontSize: 12,
                color: AppThemeColors.resolve(
                  context,
                  light: AppColors.hint,
                  dark: AppThemeDark.textDisabled,
                ),
              ),
              border: InputBorder.none,
            ),
            onCountryChanged: onPhoneCountryChanged,
            validator: (phone) {
              if (phoneCtrl.text.trim().isEmpty) return null;
              return validatePhone(
                phone ?? phoneNumberFor(selectedCountry, phoneCtrl.text),
                selectedCountry,
              );
            },
          ),
        ),
      ],
    );
  }
}

class ScheduleSection extends StatelessWidget {
  final TextEditingController dateCtrl;
  final TextEditingController timeCtrl;
  final TextEditingController endTimeCtrl;
  final TextEditingController durationCtrl;
  final TextEditingController priceCtrl;
  final VoidCallback onPickDate;
  final VoidCallback onPickTime;
  final VoidCallback onPickEndTime;

  const ScheduleSection({
    super.key,
    required this.dateCtrl,
    required this.timeCtrl,
    required this.endTimeCtrl,
    required this.durationCtrl,
    required this.priceCtrl,
    required this.onPickDate,
    required this.onPickTime,
    required this.onPickEndTime,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GuideTwoCol(
          leftLabel: 'Date',
          leftField: GuideFormField(
            controller: dateCtrl,
            hint: 'Choose date',
            readOnly: true,
            onTap: onPickDate,
          ),
          rightLabel: 'Start Time',
          rightField: GuideFormField(
            controller: timeCtrl,
            hint: 'e.g. 5:00 PM',
            readOnly: true,
            onTap: onPickTime,
          ),
        ),
        const SizedBox(height: 12),
        GuideTwoCol(
          leftLabel: 'End Time',
          leftField: GuideFormField(
            controller: endTimeCtrl,
            hint: 'e.g. 9:00 PM',
            readOnly: true,
            onTap: onPickEndTime,
          ),
          rightLabel: 'Duration',
          rightField: GuideFormField(
            controller: durationCtrl,
            hint: 'e.g. 5 hours',
            readOnly: true,
          ),
        ),
        const SizedBox(height: 12),
        const GuideFormLabel(text: 'Price per person'),
        const SizedBox(height: 6),
        GuideFormField(
          controller: priceCtrl,
          hint: 'EGP',
          keyboardType: TextInputType.number,
        ),
      ],
    );
  }
}

class LogisticsSection extends StatelessWidget {
  final TextEditingController maxTravelersCtrl;
  final TextEditingController meetingCtrl;

  const LogisticsSection({
    super.key,
    required this.maxTravelersCtrl,
    required this.meetingCtrl,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const GuideFormLabel(text: 'Maximum Travelers'),
        const SizedBox(height: 6),
        GuideFormField(
          controller: maxTravelersCtrl,
          hint: 'e.g. 8',
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 12),
        const GuideFormLabel(text: 'Meeting Point'),
        const SizedBox(height: 6),
        GuideFormField(
          controller: meetingCtrl,
          hint: 'Exact meeting point shown to tourists',
        ),
      ],
    );
  }
}

class ExtrasSection extends StatelessWidget {
  final TextEditingController includedCtrl;
  final TextEditingController notesCtrl;
  final TextEditingController languagesCtrl;

  const ExtrasSection({
    super.key,
    required this.includedCtrl,
    required this.notesCtrl,
    required this.languagesCtrl,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const GuideFormLabel(text: "What's Included"),
        const SizedBox(height: 6),
        GuideFormField(
          controller: includedCtrl,
          hint: 'Entry tickets, transport, refreshments, guide...',
          maxLines: 4,
        ),
        const SizedBox(height: 12),
        const GuideFormLabel(text: 'Important Notes'),
        const SizedBox(height: 6),
        GuideFormField(
          controller: notesCtrl,
          hint:
              'What tourists should bring, accessibility and cancellation notes',
          maxLines: 4,
        ),
        const SizedBox(height: 12),
        const GuideFormLabel(text: 'Languages'),
        const SizedBox(height: 6),
        GuideFormField(
          controller: languagesCtrl,
          hint: 'Arabic, English, Italian...',
        ),
      ],
    );
  }
}
