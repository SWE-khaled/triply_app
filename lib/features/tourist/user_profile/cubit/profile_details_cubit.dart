import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:triply/core/utils/page_load_error.dart';
import 'package:triply/core/utils/safe_emit_mixin.dart';

import '../../../common/auth/data/auth_repository.dart';
import 'profile_details_state.dart';

/// Owns the single read of `users/{uid}` for the profile header/bio.
///
/// Editing, posts and session preferences are separate cubits, so a failed
/// profile read can never overwrite the posts feed or the Settings switch.
class ProfileDetailsCubit extends Cubit<ProfileDetailsState>
    with SafeEmitMixin<ProfileDetailsState> {
  ProfileDetailsCubit({String? userId, AuthRepository? authRepository})
    : _userId = userId,
      _repository = authRepository ?? AuthRepository(),
      super(
        ProfileDetailsInitial(
          isLoading: userId != null,
          hasLoaded: userId == null,
        ),
      ) {
    final id = userId;
    if (id != null) unawaited(load(id));
  }

  String? _userId;
  final AuthRepository _repository;

  String? _loadingUserId;
  int _loadGeneration = 0;

  /// Switches the profile to the active account and discards the previous
  /// account's fields before starting the new read.
  void setAccount(String? userId) {
    if (_userId == userId) return;
    _userId = userId;
    _loadGeneration++;
    _loadingUserId = null;

    if (userId == null) {
      safeEmit(const ProfileDetailsInitial(isLoading: false, hasLoaded: true));
      return;
    }

    safeEmit(const ProfileDetailsLoading());
    unawaited(load());
  }

  /// Loads (or reloads) the profile. The first read shows the shimmer; a
  /// retry after an error keeps the error view until this resolves, matching
  /// the previous behavior.
  Future<void> load([String? userId]) async {
    final id = userId ?? _userId;
    if (id == null || _loadingUserId == id) return;
    final generation = ++_loadGeneration;
    _loadingUserId = id;
    if (state is ProfileDetailsInitial && !state.isLoading) {
      safeEmit(const ProfileDetailsLoading());
    }
    try {
      final data = await _repository.getUserProfile(id);
      if (isClosed || generation != _loadGeneration || id != _userId) return;

      final savedDisplayName = data?['displayName'];
      final savedFullName = data?['fullName'];
      final rawName =
          savedDisplayName is String && savedDisplayName.trim().isNotEmpty
          ? savedDisplayName
          : savedFullName;
      final rawPhotoUrl = data?['avatarUrl'];

      safeEmit(
        ProfileDetailsReady(
          name: rawName is String && rawName.trim().isNotEmpty
              ? rawName.trim()
              : '',
          photoUrl: rawPhotoUrl is String && rawPhotoUrl.trim().isNotEmpty
              ? rawPhotoUrl.trim()
              : '',
          photoWasCleared:
              data?['avatarUrl'] is String &&
              (data?['avatarUrl'] as String).trim().isEmpty,
          city: data?['city'] is String ? (data?['city'] as String).trim() : '',
          country: data?['country'] is String
              ? (data?['country'] as String).trim()
              : '',
          bio: data?['bio'] is String ? (data?['bio'] as String).trim() : '',
          phone: data?['phone'] is String
              ? (data?['phone'] as String).trim()
              : '',
        ),
      );
    } catch (error) {
      if (isClosed || generation != _loadGeneration || id != _userId) return;
      safeEmit(
        ProfileDetailsError(
          message: pageLoadErrorMessage(error),
          name: state.name,
          photoUrl: state.photoUrl,
          photoWasCleared: state.photoWasCleared,
          city: state.city,
          country: state.country,
          bio: state.bio,
          phone: state.phone,
          hasLoaded: state.hasLoaded,
        ),
      );
    } finally {
      if (generation == _loadGeneration) _loadingUserId = null;
    }
  }

  void retry() => unawaited(load());
}
