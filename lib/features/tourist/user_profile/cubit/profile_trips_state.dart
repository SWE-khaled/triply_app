import 'package:flutter/foundation.dart';

@immutable
class ProfileTripsState {
  const ProfileTripsState({
    this.count,
    this.isLoading = true,
    this.errorMessage,
  });

  const ProfileTripsState.signedOut()
    : count = 0,
      isLoading = false,
      errorMessage = null;

  final int? count;
  final bool isLoading;
  final String? errorMessage;
}
