import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:triply/core/utils/safe_emit_mixin.dart';

import '../data/profile_trips_repository.dart';
import 'profile_trips_state.dart';

class ProfileTripsCubit extends Cubit<ProfileTripsState>
    with SafeEmitMixin<ProfileTripsState> {
  ProfileTripsCubit({String? userId, ProfileTripsRepository? repository})
    : _userId = userId,
      _repository = repository ?? FirestoreProfileTripsRepository(),
      super(
        userId == null
            ? const ProfileTripsState.signedOut()
            : const ProfileTripsState(),
      ) {
    if (userId != null) _listen(userId);
  }

  String? _userId;
  final ProfileTripsRepository _repository;
  StreamSubscription<int>? _subscription;
  int _generation = 0;

  void setAccount(String? userId) {
    if (_userId == userId) return;
    _userId = userId;
    _generation++;
    unawaited(_subscription?.cancel());
    _subscription = null;
    if (userId == null) {
      safeEmit(const ProfileTripsState.signedOut());
      return;
    }
    safeEmit(const ProfileTripsState());
    _listen(userId);
  }

  void retry() {
    final userId = _userId;
    if (userId == null) return;
    _generation++;
    unawaited(_subscription?.cancel());
    _subscription = null;
    safeEmit(const ProfileTripsState());
    _listen(userId);
  }

  void _listen(String userId) {
    final generation = ++_generation;
    try {
      _subscription = _repository
          .watchTripsCount(userId)
          .listen(
            (count) {
              if (isClosed || generation != _generation || userId != _userId) {
                return;
              }
              safeEmit(ProfileTripsState(count: count, isLoading: false));
            },
            onError: (Object error, StackTrace stackTrace) {
              if (isClosed || generation != _generation || userId != _userId) {
                return;
              }
              safeEmit(
                ProfileTripsState(
                  count: state.count,
                  isLoading: false,
                  errorMessage:
                      'Could not load your booked trips. Please retry.',
                ),
              );
            },
          );
    } catch (error) {
      if (isClosed || generation != _generation || userId != _userId) return;
      safeEmit(
        const ProfileTripsState(
          isLoading: false,
          errorMessage: 'Could not load your booked trips. Please retry.',
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    _generation++;
    await _subscription?.cancel();
    return super.close();
  }
}
