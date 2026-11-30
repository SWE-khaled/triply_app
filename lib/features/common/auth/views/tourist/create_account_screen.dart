import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl_phone_field/countries.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:intl_phone_field/phone_number.dart';
import 'package:triply/features/common/auth/views/tourist/sign_in_screen.dart';
import 'package:triply/core/theme/app_colors.dart';
import 'package:triply/core/utils/phone_validation.dart';
import '../../../../../core/routing/app_routes.dart';
import '../../../../../core/services/app_prefs.dart';
import '../../cubit/auth_cubit.dart';
import '../../model/auth_role.dart';
import '../../widgets/auth_text_field.dart';

class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({super.key});

  static const routeName = '/create-account';

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  late final List<TextEditingController> _controllers;
  Country _selectedCountry = defaultPhoneCountry();
  PhoneNumber? _phone;

  /// Keeps the button in its loading state until Home is pushed.
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _controllers = [
      _nameController,
      _emailController,
      _phoneController,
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

  Future<void> _handleCreateAccount(AuthCubit authCubit) async {
    if (_isSubmitting || authCubit.isLoading) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    var navigated = false;
    try {
      final success = await authCubit.signUp(
        role: AuthRole.tourist,
        fullName: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
        phone: normalizePhone(
          country: _selectedCountry,
          nationalNumber: _phoneController.text,
          countryCode: _phone?.countryCode,
        ),
      );
      if (!mounted) return;

      if (!success) {
        setState(() => _isSubmitting = false);
        final message = authCubit.errorMessage;
        if (message != null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(message)));
        }
        return;
      }

      await AppPrefs.instance.setLastRole('tourist');
      await AppPrefs.instance.markOnboardingSeen('tourist');
      if (!mounted) return;

      navigated = true;
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(AppRoutes.home, (_) => false);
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
                'Discover Egypt with expert guides',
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

  // ───────────── Create Account button (Disabled / Enabled) ─────────────
  Widget _buildCreateButton(AuthCubit authCubit) {
    final isSubmitting = _isSubmitting || authCubit.isLoading;
    final enabled = _isFormFilled && !isSubmitting;

    return SizedBox(
      height: 56,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: enabled ? () => _handleCreateAccount(authCubit) : null,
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
                'Create Account',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authCubit = context.watch<AuthCubit>();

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
                      'Create Account',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1F3238),
                      ),
                    ),
                    const SizedBox(height: 24),
                    _label('Full Name'),
                    const SizedBox(height: 10),
                    AuthTextField(
                      controller: _nameController,
                      hintText: 'Ahmed Mohamed',
                      icon: Icons.person_outline,
                      validator: (value) =>
                          (value == null || value.trim().isEmpty)
                          ? 'Enter your full name'
                          : null,
                    ),
                    const SizedBox(height: 22),
                    _label('Email'),
                    const SizedBox(height: 10),
                    AuthTextField(
                      controller: _emailController,
                      hintText: 'your@email.com',
                      icon: Icons.mail_outline,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) =>
                          (value == null || !value.contains('@'))
                          ? 'Enter a valid email'
                          : null,
                    ),
                    const SizedBox(height: 22),
                    _label('Phone Number'),
                    const SizedBox(height: 10),
                    IntlPhoneField(
                      controller: _phoneController,
                      initialCountryCode: _selectedCountry.code,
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
                        hintText: '01XXXXXXXXX',
                        hintStyle: TextStyle(color: AppColors.textGrey),
                        filled: true,
                        fillColor: AppColors.fieldBackground,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 18,
                          horizontal: 16,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: AppColors.fieldBorder),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: AppColors.fieldBorder),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(
                            color: AppColors.signInDark,
                            width: 1.5,
                          ),
                        ),
                      ),
                      onChanged: (phone) => _phone = phone,
                      onCountryChanged: (country) {
                        setState(() {
                          _selectedCountry = country;
                          _phone = phoneNumberFor(
                            country,
                            _phoneController.text,
                          );
                        });
                      },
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
                    _label('Password'),
                    const SizedBox(height: 10),
                    AuthTextField(
                      controller: _passwordController,
                      hintText: '••••••••',
                      icon: Icons.lock_outline,
                      isPassword: true,
                      validator: (value) => (value == null || value.length < 6)
                          ? 'Minimum 6 characters'
                          : null,
                    ),
                    const SizedBox(height: 22),
                    _label('Confirm Password'),
                    const SizedBox(height: 10),
                    AuthTextField(
                      controller: _confirmPasswordController,
                      hintText: '••••••••',
                      icon: Icons.lock_outline,
                      isPassword: true,
                      validator: (value) => value != _passwordController.text
                          ? 'Passwords do not match'
                          : null,
                    ),
                    const SizedBox(height: 24),
                    RichText(
                      text: const TextSpan(
                        style: TextStyle(
                          color: AppColors.textGrey,
                          fontSize: 16,
                          height: 1.5,
                        ),
                        children: [
                          TextSpan(text: 'By signing up, you agree to our '),
                          TextSpan(
                            text: 'Terms of Service',
                            style: TextStyle(color: AppColors.signInDark),
                          ),
                          TextSpan(text: ' and '),
                          TextSpan(
                            text: 'Privacy Policy',
                            style: TextStyle(color: AppColors.signInDark),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),
                    _buildCreateButton(authCubit),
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
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const SignInScreen(),
                              ),
                            ),
                            child: const Text(
                              'Sign in',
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
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
