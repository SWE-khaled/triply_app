import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:triply/core/network/dio_helper.dart';
import 'package:triply/core/notification_toruist/notification_service.dart';
import 'package:triply/core/notification_toruist/notification_target.dart';
import 'core/routing/app_routes.dart';
import 'features/common/auth/views/tour_guide/tour_guide_login_screen.dart';
import 'features/common/auth/views/tour_guide/tour_guide_signup_screen.dart';
import 'features/common/auth/views/tour_guide/tour_guide_verification_screen.dart';
import 'features/common/auth/views/tourist/create_account_screen.dart';
import 'features/common/auth/views/tourist/forgot_password/view/forgot_password_screen.dart';
import 'features/common/auth/views/tourist/forgot_password/view/password_reset_success_screen.dart';
import 'features/common/auth/views/tourist/sign_in_screen.dart';
import 'features/common/role_selection/view/role_selection_screen.dart';
import 'features/tourist/onboarding/cubit/onboarding_preference_cubit.dart';
import 'features/tourist/onboarding/view/onboarding_screen.dart';
import 'features/tourist/user_profile/view/emergency_screen.dart';
import 'features/tourist/checkout/paymob_settings.dart';
import 'features/tourist/user_profile/view/privacy_security_screen.dart';
import 'features/tourist/user_profile/view/profile_screen.dart';
import 'features/support/contact_us/view/contact_us_screen.dart';
import 'firebase_options.dart';
import 'features/splash/cubit/startup_cubit.dart';
import 'features/splash/cubit/startup_state.dart';
import 'features/splash/view/startup_gate.dart';
import 'features/tour_guide/onboarding/view/tour_guide_onboarding_screen.dart';
import 'features/admin_dashboard/d_auth/view/admin_login_view.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'core/services/app_prefs.dart';
import 'features/common/auth/cubit/auth_cubit.dart';
import 'features/tourist/home/view/home_screen.dart';
import 'features/tourist/notifications/view/notifications_screen.dart';
import 'features/tourist/search/view/search_screen.dart';
import 'features/tourist/home/cubit/home_cubit.dart';
import 'features/tourist/home/cubit/home_guides_cubit.dart';
import 'features/tourist/home/cubit/home_places_cubit.dart';
import 'features/tourist/home/cubit/home_trips_cubit.dart';
import 'features/tourist/map/cubit/map_cubit.dart';
import 'features/tourist/community/cubit/community_cubit.dart';
import 'features/tourist/community/cubit/community_stories_cubit.dart';
import 'features/tourist/community/cubit/publish_content_cubit.dart';
import 'features/tourist/my_trips/cubit/booking_cancellation_cubit.dart';
import 'features/tourist/my_trips/cubit/my_trips_cubit.dart';
import 'features/tourist/user_profile/cubit/logout_cubit.dart';
import 'features/tourist/user_profile/cubit/profile_cubit.dart';
import 'features/tourist/user_profile/cubit/profile_details_cubit.dart';
import 'features/tourist/user_profile/cubit/profile_posts_cubit.dart';
import 'features/tourist/user_profile/cubit/profile_trips_cubit.dart';
import 'features/tourist/user_profile/cubit/update_profile_cubit.dart';
import 'features/tourist/trip_details/cubit/guide_phone_cubit.dart';
import 'features/tourist/trip_details/cubit/trip_details_cubit.dart';
import 'features/tourist/popular/cubit/popular_cubit.dart';
import 'features/tourist/guides/cubit/guides_cubit.dart';
import 'features/tourist/trips/cubit/trips_cubit.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AppBootstrap());
}

class AppBootstrap extends StatefulWidget {
  const AppBootstrap({super.key});

  @override
  State<AppBootstrap> createState() => _AppBootstrapState();
}

class _AppBootstrapState extends State<AppBootstrap> {
  static const _firebaseInitializationTimeout = Duration(seconds: 20);

  bool _initializing = true;
  Object? _initializationError;

  @override
  void initState() {
    super.initState();
    unawaited(_initialize());
  }

  Future<void> _initialize() async {
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        ).timeout(_firebaseInitializationTimeout);
      }
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
      try {
        await dotenv.load(fileName: '.env');
      } catch (_) {}
      PaymobSettings.initialize();
      DioHelper().initialization();

      if (!mounted) return;
      setState(() {
        _initializing = false;
        _initializationError = null;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_initializeNotifications());
      });
    } catch (error, stackTrace) {
      debugPrint('AppBootstrap.initialize failed — $error');
      debugPrintStack(stackTrace: stackTrace);
      if (!mounted) return;
      setState(() {
        _initializing = false;
        _initializationError = error;
      });
    }
  }

  Future<void> _initializeNotifications() async {
    try {
      await NotificationService().initFCM();
    } catch (error, stackTrace) {
      debugPrint('AppBootstrap notification initialization failed — $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  void _retryInitialization() {
    setState(() {
      _initializing = true;
      _initializationError = null;
    });
    unawaited(_initialize());
  }

  @override
  Widget build(BuildContext context) {
    if (_initializing) {
      return const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          backgroundColor: Color(0xFFF8F4E9),
          body: Center(
            child: CircularProgressIndicator(color: Color(0xFF0E5261)),
          ),
        ),
      );
    }

    if (_initializationError != null) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: _InitializationErrorScreen(onRetry: _retryInitialization),
      );
    }

    return const MyApp();
  }
}

class _InitializationErrorScreen extends StatelessWidget {
  const _InitializationErrorScreen({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F4E9),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.cloud_off_outlined,
                  size: 56,
                  color: Color(0xFF0E5261),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Could not start Triply',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0E5261),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Triply could not finish setting up. Please try again.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF6B7478)),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: onRetry,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0E5261),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 14,
                    ),
                  ),
                  child: const Text('Try again'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(lazy: false, create: (_) => AuthCubit()),
        BlocProvider(lazy: false, create: (_) => ThemeCubit()),
        BlocProvider(lazy: false, create: (_) => StartupCubit()..resolve()),
        BlocProvider(create: (_) => HomeCubit()),
        BlocProvider(create: (_) => HomePlacesCubit()),
        BlocProvider(create: (_) => HomeGuidesCubit()),
        BlocProvider(create: (_) => HomeTripsCubit()),
        BlocProvider(
          create: (context) =>
              ProfileCubit(userId: context.read<AuthCubit>().user?.uid),
        ),
        BlocProvider(
          create: (context) =>
              ProfileDetailsCubit(userId: context.read<AuthCubit>().user?.uid),
        ),
        BlocProvider(
          create: (context) =>
              ProfilePostsCubit(userId: context.read<AuthCubit>().user?.uid),
        ),
        BlocProvider(
          create: (context) =>
              ProfileTripsCubit(userId: context.read<AuthCubit>().user?.uid),
        ),
        BlocProvider(
          create: (context) => UpdateProfileCubit(
            onUpdated: () => context.read<AuthCubit>().refreshUser(),
          ),
        ),
        BlocProvider(
          create: (context) =>
              LogoutCubit(onSignOut: () => context.read<AuthCubit>().signOut()),
        ),
        BlocProvider(create: (_) => OnboardingPreferenceCubit()),
        // Community feeds and publishing are independent so a publishing
        // failure can never replace either feed's state.
        BlocProvider(create: (_) => CommunityPostsCubit()),
        BlocProvider(create: (_) => CommunityStoriesCubit()),
        BlocProvider(
          create: (context) => PublishContentCubit(
            onPostPublished: (post) =>
                context.read<CommunityPostsCubit>().addPost(post),
            onStoryPublished: (story) =>
                context.read<CommunityStoriesCubit>().addStory(story),
          ),
        ),
        BlocProvider(create: (_) => MapCubit()),
        BlocProvider(create: (_) => MyTripsCubit()),
        BlocProvider(
          create: (context) => BookingCancellationCubit(
            onCancelled: () => context.read<MyTripsCubit>().refresh(),
          ),
        ),
        BlocProvider(create: (_) => TripDetailsCubit()),
        BlocProvider(create: (_) => GuidePhoneCubit()),
        BlocProvider(create: (_) => PopularCubit()),
        BlocProvider(create: (_) => GuidesCubit()),
        BlocProvider(create: (_) => TripsCubit()),
      ],
      child: BlocListener<AuthCubit, AuthState>(
        listener: (context, state) async {
          if (state is AuthSuccess) {
            context.read<ProfileDetailsCubit>().setAccount(state.user.uid);
            context.read<ProfilePostsCubit>().setAccount(state.user.uid);
            context.read<ProfileTripsCubit>().setAccount(state.user.uid);
            context.read<CommunityStoriesCubit>().setAccount(state.user.uid);
          } else if (state is AuthUnauthenticated) {
            context.read<ProfileDetailsCubit>().setAccount(null);
            context.read<ProfilePostsCubit>().setAccount(null);
            context.read<ProfileTripsCubit>().setAccount(null);
            context.read<CommunityStoriesCubit>().setAccount(null);
          }

          final accountId = state is AuthSuccess ? state.user.uid : null;
          final role = state is AuthSuccess
              ? state.role?.value ?? await AppPrefs.instance.lastRole()
              : null;
          if (!context.mounted) return;
          await context.read<ThemeCubit>().loadForAccount(
            accountId,
            role: role,
          );
        },
        child: BlocListener<StartupCubit, StartupState>(
          listener: (context, state) {
            if (state is StartupReady) {
              NotificationNavigator.notifyReady();
            }
          },
          child: BlocBuilder<ThemeCubit, bool>(
            builder: (context, isDark) => MaterialApp(
              navigatorKey: NotificationNavigator.navigatorKey,
              title: 'Triply',
              debugShowCheckedModeBanner: false,
              theme: buildAppTheme(),
              darkTheme: buildAppDarkTheme(),
              themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
              onGenerateInitialRoutes: (_) => [
                AppRoutes.splash(nextPageBuilder: (_) => const StartupGate()),
              ],
              routes: {
                AppRoutes.home: (context) => const HomeScreen(),
                AppRoutes.search: (context) => const SearchScreen(),
                AppRoutes.notifications: (context) =>
                    const NotificationsScreen(),
                AppRoutes.onboarding: (context) => const OnboardingScreen(),
                AppRoutes.roleSelection: (context) =>
                    const RoleSelectionScreen(),
                AppRoutes.guideOnboarding: (context) =>
                    const TourGuideOnboardingScreen(),
                AppRoutes.guideLogin: (context) => const TourGuideLoginScreen(),
                AppRoutes.guideSignup: (context) =>
                    const TourGuideSignupScreen(),
                AppRoutes.guideVerification: (context) =>
                    const TourGuideVerificationScreen(),
                AdminRoutes.login: (context) => const AdminLoginView(),
                AppRoutes.signIn: (context) => const SignInScreen(),
                AppRoutes.createAccount: (context) =>
                    const CreateAccountScreen(),
                ForgotPasswordScreen.routeName: (context) =>
                    const ForgotPasswordScreen(),
                AppRoutes.passwordResetSuccess: (context) =>
                    const PasswordResetSuccessScreen(),
                AppRoutes.profile: (context) => const ProfileScreen(),
                AppRoutes.privacySecurity: (context) =>
                    const PrivacySecurityScreen(),
                AppRoutes.emergency: (context) => const EmergencyScreen(),
                AppRoutes.contactUs: (context) => const ContactUsScreen(),
              },
            ),
          ),
        ),
      ),
    );
  }
}
