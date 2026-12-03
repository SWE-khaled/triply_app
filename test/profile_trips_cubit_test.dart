import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:triply/features/tourist/user_profile/cubit/profile_trips_cubit.dart';
import 'package:triply/features/tourist/user_profile/data/profile_trips_repository.dart';

void main() {
  test('only pending and confirmed bookings count as Trips', () {
    expect(
      FirestoreProfileTripsRepository.countBookings([
        {'status': 'pending'},
        {'status': 'confirmed'},
        {'status': 'cancelled'},
        {'status': 'expired'},
        <String, dynamic>{},
      ]),
      2,
    );
  });

  test(
    'booking count updates live and clears when the account changes',
    () async {
      final repository = _FakeProfileTripsRepository();
      final cubit = ProfileTripsCubit(repository: repository);
      addTearDown(cubit.close);
      addTearDown(repository.close);

      cubit.setAccount('account-a');
      repository.streams['account-a']!.add(3);
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.count, 3);
      expect(cubit.state.isLoading, isFalse);

      cubit.setAccount('account-b');
      expect(cubit.state.count, isNull);
      expect(cubit.state.isLoading, isTrue);

      repository.streams['account-a']!.add(99);
      repository.streams['account-b']!.add(1);
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.count, 1);

      cubit.setAccount(null);
      expect(cubit.state.count, 0);
      expect(cubit.state.isLoading, isFalse);
    },
  );
}

class _FakeProfileTripsRepository implements ProfileTripsRepository {
  final streams = <String, StreamController<int>>{};

  @override
  Stream<int> watchTripsCount(String userId) {
    final controller = StreamController<int>();
    streams[userId] = controller;
    return controller.stream;
  }

  Future<void> close() async {
    for (final stream in streams.values) {
      await stream.close();
    }
  }
}
