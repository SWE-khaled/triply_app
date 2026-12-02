import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../routing/app_routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme_colors.dart';
import '../theme/app_theme_dark.dart';
import '../../features/common/auth/cubit/auth_cubit.dart';

/// Prompts signed-out visitors to authenticate before continuing an action.
class SignInRequiredDialog extends StatelessWidget {
  const SignInRequiredDialog({super.key});

  static Future<void> show(BuildContext context) => showDialog<void>(
    context: context,
    builder: (_) => const SignInRequiredDialog(),
  );

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: AppThemeColors.resolve(
      context,
      light: Colors.white,
      dark: AppThemeDark.surfaceDefault,
    ),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    title: const Text('Sign In Required'),
    content: const Text(
      'You need to sign in to continue and access this feature.',
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Close'),
      ),
      FilledButton(
        onPressed: () {
          Navigator.of(context).pop();
          Navigator.of(context).pushNamed(AppRoutes.signIn);
        },
        style: FilledButton.styleFrom(backgroundColor: AppColors.primaryTeal),
        child: const Text('Go to Sign In'),
      ),
    ],
  );
}

/// Shows the reusable sign-in prompt only while there is no Firebase user.
Future<bool> requireSignIn(BuildContext context) async {
  if (context.read<AuthCubit>().user != null) return true;
  await SignInRequiredDialog.show(context);
  return false;
}
