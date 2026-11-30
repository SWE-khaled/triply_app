import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl_phone_field/countries.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:triply/features/common/auth/cubit/auth_cubit.dart';
import 'package:triply/features/common/auth/model/auth_role.dart';
import 'package:triply/core/theme/app_colors.dart';
import 'package:triply/core/utils/phone_validation.dart';

import '../../../../../core/routing/app_routes.dart';
import '../../../../../core/services/app_prefs.dart';
import '../../widgets/auth_text_field.dart';

class TourGuideSignupScreen extends StatefulWidget {
  const TourGuideSignupScreen({super.key});

  @override
  State<TourGuideSignupScreen> createState() => _TourGuideSignupScreenState();
}

class _TourGuideSignupScreenState extends State<TourGuideSignupScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  Country _selectedCountry = defaultPhoneCountry();

  late final List<TextEditingController> _controllers;

  /// Keeps the button in its loading state until Verification opens.
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _controllers = [
      _nameController,
      _phoneController,
      _emailController,
      _passwordController,
      _confirmPasswordController,
    ];
    for (final c in _controllers) {
      c.addListener(_onFieldChanged);
    }
  }

  void _onFieldChanged() => setState(() {});

  /// الزرار يبقى Disabled (رمادي) لحد ما كل الحقول تتملي
  bool get _isFormFilled => _controllers.every((c) => c.text.trim().isNotEmpty);

  @override
  void dispose() {
    for (final c in _controllers) {
      c.removeListener(_onFieldChanged);
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _handleRegister(AuthCubit cubit) async {
    if (_isSubmitting || cubit.isLoading) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    var navigated = false;
    try {
      final success = await cubit.signUp(
        role: AuthRole.guide,
        fullName: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
        phone: normalizePhone(
          country: _selectedCountry,
          nationalNumber: _phoneController.text,
        ),
        licenseNumber: '',
        languages: const ['Arabic', 'English'], // default; can extend later
      );

      if (!mounted) return;

      if (!success) {
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(cubit.errorMessage ?? 'Registration failed'),
            backgroundColor: Colors.red.shade700,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
        return;
      }

      // The account exists and the session is live: remember the guide
      // flow so the app reopens on the verification/dashboard next launch.
      await AppPrefs.instance.setLastRole('guide');
      await AppPrefs.instance.markOnboardingSeen('guide');
      if (!mounted) return;

      navigated = true;
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.guideVerification,
        (route) => false,
      );
    } finally {
      if (!navigated && mounted && _isSubmitting) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  // ───────────── Header ─────────────
  Widget _buildHeader() {
    return Container(
      height: 248,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFF0E5566), Color(0xFF020B0D)],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(48),
          bottomRight: Radius.circular(48),
        ),
      ),
      child: Stack(
        children: [
          Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.only(top: 78),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      'assets/images/edits/Frame 1.png',
                      width: 40,
                      height: 62,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Image.asset(
                    'assets/images/edits/Frame 2.png',
                    height: 38,
                    width: 93,
                    fit: BoxFit.contain,
                  ),
                ],
              ),
            ),
          ),
          const Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: EdgeInsets.only(top: 168),
              child: Text(
                'Create your professional guide account.',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: Color(0xFF1F3238),
      ),
    );
  }

  // ───────────── Continue button (Disabled / Enabled) ─────────────
  Widget _buildContinueButton(AuthCubit cubit) {
    final isSubmitting = _isSubmitting || cubit.isLoading;
    final enabled = _isFormFilled && !isSubmitting;

    return SizedBox(
      height: 56,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: enabled ? () => _handleRegister(cubit) : null,
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: AppColors.darkTeal,
          foregroundColor: Colors.white,
          disabledBackgroundColor: isSubmitting
              ? AppColors.darkTeal
              : const Color(0xFFE8ECEC),
          disabledForegroundColor: isSubmitting
              ? Colors.white
              : const Color(0xFF7A8B8F),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        child: isSubmitting
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
            : const Text(
                'Continue to Verification',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        final cubit = context.read<AuthCubit>();
        return Scaffold(
          backgroundColor: Colors.white,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Become a Triply Guide',
                          style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1F3238),
                          ),
                        ),
                        const SizedBox(height: 24),
                        _label('Full name'),
                        const SizedBox(height: 10),
                        AuthTextField(
                          controller: _nameController,
                          hintText: 'Your full legal name',
                          icon: Icons.person_outline,
                          validator: (v) => (v == null || v.trim().length < 3)
                              ? 'Enter your full name (min 3 characters)'
                              : null,
                        ),
                        const SizedBox(height: 22),
                        _label('Phone number'),
                        const SizedBox(height: 10),
                        IntlPhoneField(
                          controller: _phoneController,
                          initialCountryCode: _selectedCountry.code,
                          countries: phoneCountries,
                          keyboardType: TextInputType.phone,
                          showCountryFlag: true,
                          showDropdownIcon: true,
                          disableLengthCheck: true,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          style: const TextStyle(fontSize: 15),
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(
                              phoneMaxLength(_selectedCountry),
                            ),
                          ],
                          decoration: InputDecoration(
                            hintText: phoneHintFor(_selectedCountry),
                            hintStyle: TextStyle(color: AppColors.textGrey),
                            filled: true,
                            fillColor: AppColors.fieldBackground,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 18,
                              horizontal: 16,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(
                                color: AppColors.fieldBorder,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(
                                color: AppColors.fieldBorder,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(
                                color: AppColors.signInDark,
                                width: 1.5,
                              ),
                            ),
                          ),
                          onCountryChanged: (country) =>
                              setState(() => _selectedCountry = country),
                          validator: (phone) => validatePhone(
                            phone ??
                                phoneNumberFor(
                                  _selectedCountry,
                                  _phoneController.text,
                                ),
                            _selectedCountry,
                          ),
                        ),
                        const SizedBox(height: 22),
                        _label('Email address'),
                        const SizedBox(height: 10),
                        AuthTextField(
                          controller: _emailController,
                          hintText: 'guide@email.com',
                          icon: Icons.mail_outline,
                          keyboardType: TextInputType.emailAddress,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Email is required';
                            }
                            if (!v.contains('@') || !v.contains('.')) {
                              return 'Enter a valid email address';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 22),
                        _label('Password'),
                        const SizedBox(height: 10),
                        AuthTextField(
                          controller: _passwordController,
                          hintText: 'Enter your password',
                          icon: Icons.lock_outline,
                          isPassword: true,
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return 'Password is required';
                            }
                            if (v.length < 6) {
                              return 'Minimum 6 characters';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 22),
                        _label('Confirm password'),
                        const SizedBox(height: 10),
                        AuthTextField(
                          controller: _confirmPasswordController,
                          hintText: 'Repeat your password',
                          icon: Icons.lock_outline,
                          isPassword: true,
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return 'Please confirm your password';
                            }
                            if (v != _passwordController.text) {
                              return 'Passwords do not match';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 28),
                        _buildContinueButton(cubit),
                        const SizedBox(height: 28),
                        Center(
                          child: Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              const Text(
                                'Already have an account? ',
                                style: TextStyle(
                                  color: AppColors.textGrey,
                                  fontSize: 16,
                                ),
                              ),
                              GestureDetector(
                                onTap: () => Navigator.of(
                                  context,
                                ).pushNamed(AppRoutes.guideLogin),
                                child: const Text(
                                  'Log In',
                                  style: TextStyle(
                                    color: AppColors.signInDark,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
